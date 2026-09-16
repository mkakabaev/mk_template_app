#include "image_processor.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define STB_IMAGE_IMPLEMENTATION
#define STBI_ONLY_JPEG
#define STBI_ONLY_PNG
#include "stb_image.h"

#define STB_IMAGE_WRITE_IMPLEMENTATION
#include "stb_image_write.h"

#define STB_IMAGE_RESIZE_IMPLEMENTATION
#include "stb_image_resize2.h"

static void set_error(char *err_buf, int err_buf_len, const char *message) {
  if (err_buf == NULL || err_buf_len <= 0) {
    return;
  }
  snprintf(err_buf, (size_t)err_buf_len, "%s", message);
}

static unsigned char *load_rgb(const char *in_path, int *width, int *height,
                               char *err_buf, int err_buf_len) {
  int channels = 0;
  unsigned char *input =
      stbi_load(in_path, width, height, &channels, /*desired_channels=*/3);
  if (input == NULL) {
    const char *reason = stbi_failure_reason();
    set_error(err_buf, err_buf_len,
              reason != NULL ? reason : "failed to load image");
  }
  return input;
}

FFI_PLUGIN_EXPORT int scale_image(const char *in_path, int max_w, int max_h,
                                  const char *out_path, char *err_buf,
                                  int err_buf_len) {
  if (in_path == NULL || out_path == NULL || max_w <= 0 || max_h <= 0) {
    set_error(err_buf, err_buf_len, "invalid arguments");
    return IMAGE_PROCESSOR_ERR_ARGS;
  }

  int width = 0;
  int height = 0;
  unsigned char *input =
      load_rgb(in_path, &width, &height, err_buf, err_buf_len);
  if (input == NULL) {
    return IMAGE_PROCESSOR_ERR_LOAD;
  }

  float scale_w = (float)max_w / (float)width;
  float scale_h = (float)max_h / (float)height;
  float scale = scale_w < scale_h ? scale_w : scale_h;
  if (scale > 1.0f) {
    scale = 1.0f;
  }

  int out_w = (int)((float)width * scale);
  int out_h = (int)((float)height * scale);
  if (out_w < 1) {
    out_w = 1;
  }
  if (out_h < 1) {
    out_h = 1;
  }

  unsigned char *output = NULL;
  if (out_w == width && out_h == height) {
    output = input;
  } else {
    output = stbir_resize_uint8_linear(input, width, height, 0, NULL, out_w,
                                       out_h, 0, STBIR_RGB);
    if (output == NULL) {
      stbi_image_free(input);
      set_error(err_buf, err_buf_len, "failed to resize image");
      return IMAGE_PROCESSOR_ERR_PROCESS;
    }
  }

  const int write_ok =
      stbi_write_jpg(out_path, out_w, out_h, 3, output, /*quality=*/90);
  if (output != input) {
    free(output);
  }
  stbi_image_free(input);

  if (!write_ok) {
    set_error(err_buf, err_buf_len, "failed to write jpeg");
    return IMAGE_PROCESSOR_ERR_WRITE;
  }

  return IMAGE_PROCESSOR_OK;
}

static void copy_pixel(const unsigned char *input, int input_index,
                       unsigned char *output, int output_index) {
  output[output_index] = input[input_index];
  output[output_index + 1] = input[input_index + 1];
  output[output_index + 2] = input[input_index + 2];
}

FFI_PLUGIN_EXPORT int rotate_image(const char *in_path, int degrees,
                                   const char *out_path, char *err_buf,
                                   int err_buf_len) {
  if (in_path == NULL || out_path == NULL ||
      (degrees != 0 && degrees != 90 && degrees != 180 && degrees != 270)) {
    set_error(err_buf, err_buf_len,
              "degrees must be one of 0, 90, 180, or 270");
    return IMAGE_PROCESSOR_ERR_ARGS;
  }

  int width = 0;
  int height = 0;
  unsigned char *input =
      load_rgb(in_path, &width, &height, err_buf, err_buf_len);
  if (input == NULL) {
    return IMAGE_PROCESSOR_ERR_LOAD;
  }

  const int out_w = (degrees == 90 || degrees == 270) ? height : width;
  const int out_h = (degrees == 90 || degrees == 270) ? width : height;
  const size_t output_size = (size_t)out_w * (size_t)out_h * 3;
  unsigned char *output = (unsigned char *)malloc(output_size);
  if (output == NULL) {
    stbi_image_free(input);
    set_error(err_buf, err_buf_len, "failed to allocate rotated image");
    return IMAGE_PROCESSOR_ERR_PROCESS;
  }

  for (int y = 0; y < height; ++y) {
    for (int x = 0; x < width; ++x) {
      int out_x = x;
      int out_y = y;
      if (degrees == 90) {
        out_x = height - 1 - y;
        out_y = x;
      } else if (degrees == 180) {
        out_x = width - 1 - x;
        out_y = height - 1 - y;
      } else if (degrees == 270) {
        out_x = y;
        out_y = width - 1 - x;
      }
      copy_pixel(input, (y * width + x) * 3, output,
                 (out_y * out_w + out_x) * 3);
    }
  }

  const int write_ok =
      stbi_write_jpg(out_path, out_w, out_h, 3, output, /*quality=*/90);
  free(output);
  stbi_image_free(input);

  if (!write_ok) {
    set_error(err_buf, err_buf_len, "failed to write jpeg");
    return IMAGE_PROCESSOR_ERR_WRITE;
  }

  return IMAGE_PROCESSOR_OK;
}
