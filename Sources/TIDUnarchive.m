#import "TIDUnarchive.h"

#include <archive.h>
#include <archive_entry.h>
#include <string.h>

int TIDUnarchive(NSString *tarPath, NSString *destinationPath)
{
	struct archive *in = archive_read_new();
	struct archive *out = archive_write_disk_new();
	if (!in || !out) return -1;

	archive_read_support_format_all(in);
	archive_read_support_filter_all(in);
	archive_write_disk_set_options(out, ARCHIVE_EXTRACT_TIME | ARCHIVE_EXTRACT_PERM | ARCHIVE_EXTRACT_FFLAGS | ARCHIVE_EXTRACT_OWNER);
	archive_write_disk_set_standard_lookup(out);

	if (archive_read_open_filename(in, tarPath.UTF8String, 10240) != ARCHIVE_OK) {
		archive_read_free(in);
		archive_write_free(out);
		return -1;
	}

	[[NSFileManager defaultManager] createDirectoryAtPath:destinationPath withIntermediateDirectories:YES attributes:nil error:nil];

	struct archive_entry *entry = NULL;
	int status = 0;
	for (;;) {
		int r = archive_read_next_header(in, &entry);
		if (r == ARCHIVE_EOF) break;
		if (r < ARCHIVE_WARN) { status = r; break; }

		const char *name = archive_entry_pathname(entry);
		if (!name || strstr(name, "..")) continue;

		char fullPath[PATH_MAX];
		snprintf(fullPath, sizeof(fullPath), "%s/%s", destinationPath.UTF8String, name);
		archive_entry_set_pathname(entry, fullPath);

		r = archive_write_header(out, entry);
		if (r < ARCHIVE_WARN) { status = r; break; }
		if (archive_entry_size(entry) > 0) {
			const void *buffer;
			size_t size;
			la_int64_t offset;
			for (;;) {
				r = archive_read_data_block(in, &buffer, &size, &offset);
				if (r == ARCHIVE_EOF) break;
				if (r < ARCHIVE_OK) { status = r; break; }
				r = archive_write_data_block(out, buffer, size, offset);
				if (r < ARCHIVE_OK) { status = r; break; }
			}
			if (status != 0) break;
		}
	}

	archive_read_close(in);
	archive_read_free(in);
	archive_write_close(out);
	archive_write_free(out);
	return status;
}
