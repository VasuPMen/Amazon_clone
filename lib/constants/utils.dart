import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

void showSnackBar(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(text),
    ),
  );
}

Future<List<File>> pickImages() async {
  List<File> images = [];
  try {
    print('DEBUG: Starting image picker...');
    
    final ImagePicker picker = ImagePicker();
    
    // Try to pick multiple images with different options
    final List<XFile> pickedFiles = await picker.pickMultiImage(
      imageQuality: 80, // Compress images to save space
      maxWidth: 1920, // Limit max width
      maxHeight: 1080, // Limit max height
    );
    
    print('DEBUG: Image picker result: ${pickedFiles.length} files');
    
    if (pickedFiles.isNotEmpty) {
      for (XFile file in pickedFiles) {
        try {
          File imageFile = File(file.path);
          if (await imageFile.exists()) {
            images.add(imageFile);
            print('DEBUG: Added image: ${file.path}');
          } else {
            print('DEBUG: File does not exist: ${file.path}');
          }
        } catch (e) {
          print('DEBUG: Error processing file ${file.path}: $e');
        }
      }
    } else {
      print('DEBUG: No images selected');
    }
  } catch (e) {
    print('DEBUG: Error in pickImages: $e');
    debugPrint('Error picking images: $e');
  }
  print('DEBUG: Returning ${images.length} images');
  return images;
}

Future<File?> pickSingleImage() async {
  try {
    print('DEBUG: Starting single image picker...');
    
    final ImagePicker picker = ImagePicker();
    
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1920,
      maxHeight: 1080,
    );
    
    if (pickedFile != null) {
      File imageFile = File(pickedFile.path);
      if (await imageFile.exists()) {
        print('DEBUG: Single image selected: ${pickedFile.path}');
        return imageFile;
      } else {
        print('DEBUG: Selected file does not exist: ${pickedFile.path}');
        return null;
      }
    } else {
      print('DEBUG: No single image selected');
      return null;
    }
  } catch (e) {
    print('DEBUG: Error in pickSingleImage: $e');
    debugPrint('Error picking single image: $e');
    return null;
  }
}

Future<File?> pickSingleImageFromCamera() async {
  try {
    print('DEBUG: Starting camera image picker...');
    
    final ImagePicker picker = ImagePicker();
    
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
      maxWidth: 1920,
      maxHeight: 1080,
    );
    
    if (pickedFile != null) {
      File imageFile = File(pickedFile.path);
      if (await imageFile.exists()) {
        print('DEBUG: Camera image selected: ${pickedFile.path}');
        return imageFile;
      } else {
        print('DEBUG: Camera file does not exist: ${pickedFile.path}');
        return null;
      }
    } else {
      print('DEBUG: No camera image selected');
      return null;
    }
  } catch (e) {
    print('DEBUG: Error in pickSingleImageFromCamera: $e');
    debugPrint('Error picking camera image: $e');
    return null;
  }
}

// Check if device has photos available
Future<bool> checkPhotoAvailability() async {
  try {
    final ImagePicker picker = ImagePicker();
    // Try to get a single image to test if gallery is accessible
    final XFile? testFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1, // Minimal size for testing
      maxHeight: 1,
    );
    return testFile != null;
  } catch (e) {
    print('DEBUG: Photo availability check failed: $e');
    return false;
  }
}

// Alternative method using file_picker as fallback
Future<List<File>> pickImagesWithFallback() async {
  List<File> images = [];
  try {
    print('DEBUG: Trying image_picker first...');
    images = await pickImages();
    
    // If image_picker fails, try file_picker
    if (images.isEmpty) {
      print('DEBUG: image_picker failed, trying file_picker...');
      try {
        var files = await FilePicker.platform.pickFiles(
          type: FileType.image,
          allowMultiple: true,
          allowCompression: true,
        );
        
        if (files != null && files.files.isNotEmpty) {
          for (var file in files.files) {
            if (file.path != null) {
              File imageFile = File(file.path!);
              if (await imageFile.exists()) {
                images.add(imageFile);
                print('DEBUG: Added image via file_picker: ${file.path}');
              }
            }
          }
        }
      } catch (e) {
        print('DEBUG: file_picker also failed: $e');
      }
    }
  } catch (e) {
    print('DEBUG: Error in pickImagesWithFallback: $e');
  }
  return images;
}
