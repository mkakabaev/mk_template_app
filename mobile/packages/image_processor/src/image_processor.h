#ifndef IMAGE_PROCESSOR_H_
#define IMAGE_PROCESSOR_H_

#include <stdint.h>

#if _WIN32
#define FFI_PLUGIN_EXPORT __declspec(dllexport)
#else
#define FFI_PLUGIN_EXPORT
#endif

/// Error codes returned by image processing operations.
enum ImageProcessorError {
  IMAGE_PROCESSOR_OK = 0,
  IMAGE_PROCESSOR_ERR_ARGS = 1,
  IMAGE_PROCESSOR_ERR_LOAD = 2,
  IMAGE_PROCESSOR_ERR_PROCESS = 3,
  IMAGE_PROCESSOR_ERR_WRITE = 4,
};

/// Synchronously decode [in_path], fit within [max_w] x [max_h] (downscale only,
/// aspect preserved), and write a JPEG to [out_path].
///
/// On failure, writes a short message into [err_buf] (when non-null) and returns
/// a non-zero [ImageProcessorError] code.
FFI_PLUGIN_EXPORT int scale_image(const char *in_path, int max_w, int max_h,
                                  const char *out_path, char *err_buf,
                                  int err_buf_len);

/// Synchronously rotate [in_path] clockwise by [degrees] and write a JPEG to
/// [out_path]. Supported values are 0, 90, 180, and 270.
///
/// On failure, writes a short message into [err_buf] (when non-null) and returns
/// a non-zero [ImageProcessorError] code.
FFI_PLUGIN_EXPORT int rotate_image(const char *in_path, int degrees,
                                   const char *out_path, char *err_buf,
                                   int err_buf_len);

#endif  // IMAGE_PROCESSOR_H_
