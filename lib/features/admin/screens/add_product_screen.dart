import 'dart:io';
import 'dart:convert'; // Added for base64Decode

import 'package:flutter_application_1/common/widgets/custom_button.dart';
import 'package:flutter_application_1/common/widgets/custom_textfield.dart';
import 'package:flutter_application_1/constants/global_variables.dart';
import 'package:flutter_application_1/constants/utils.dart';
import 'package:flutter_application_1/features/admin/services/admin_services.dart';
import 'package:flutter_carousel_widget/flutter_carousel_widget.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';

class AddProductScreen extends StatefulWidget {
  static const String routeName = '/add-product';
  const AddProductScreen({Key? key}) : super(key: key);

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final TextEditingController productNameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  final AdminServices adminServices = AdminServices();

  String category = 'Mobiles';
  List<File> images = [];
  final _addProductFormKey = GlobalKey<FormState>();

  @override
  void dispose() {
    super.dispose();
    productNameController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    quantityController.dispose();
  }

  List<String> productCategories = [
    'Mobiles',
    'Essentials',
    'Appliances',
    'Books',
    'Fashion'
  ];

  void sellProduct() {
    if (_addProductFormKey.currentState!.validate() && images.isNotEmpty) {
      adminServices.sellProduct(
        context: context,
        name: productNameController.text,
        description: descriptionController.text,
        price: double.parse(priceController.text),
        quantity: double.parse(quantityController.text),
        category: category,
        images: images,
      );
    }
  }

  void selectImages() async {
    try {
      // Show dialog to choose between camera and gallery
      String? source = await showDialog<String>(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Select Image Source'),
            content: const Text('Choose how you want to add images'),
            actions: [
              TextButton.icon(
                onPressed: () => Navigator.of(context).pop('gallery'),
                icon: const Icon(Icons.photo_library),
                label: const Text('Gallery'),
              ),
              TextButton.icon(
                onPressed: () => Navigator.of(context).pop('camera'),
                icon: const Icon(Icons.camera_alt),
                label: const Text('Camera'),
              ),
              TextButton.icon(
                onPressed: () => Navigator.of(context).pop('test'),
                icon: const Icon(Icons.image),
                label: const Text('Test Image'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ],
          );
        },
      );

      if (source == null) return;

      List<File> res = [];
      
      if (source == 'gallery') {
        res = await pickImagesWithFallback();
      } else if (source == 'camera') {
        File? cameraImage = await pickSingleImageFromCamera();
        if (cameraImage != null) {
          res = [cameraImage];
        }
      } else if (source == 'test') {
        // Create a test image for debugging
        res = await createTestImage();
      }

      if (res.isNotEmpty) {
        // Validate images before adding them
        List<File> validImages = await validateImages(res);
        
        if (validImages.isNotEmpty) {
          setState(() {
            images = validImages;
          });
          showSnackBar(context, '${validImages.length} image(s) selected successfully!');
        } else {
          showSnackBar(context, 'No valid images selected');
        }
      } else {
        showSnackBar(context, 'No images selected');
      }
    } catch (e) {
      showSnackBar(context, 'Error selecting images: $e');
    }
  }

  Future<List<File>> createTestImage() async {
    try {
      // Create a simple test image file using a base64 encoded minimal PNG
      Directory tempDir = Directory.systemTemp;
      File testImage = File('${tempDir.path}/test_image.png');
      
      // Create a minimal 1x1 pixel PNG image (base64 encoded)
      String base64Image = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';
      
      // Decode base64 to bytes and write to file
      List<int> imageBytes = base64Decode(base64Image);
      await testImage.writeAsBytes(imageBytes);
      
      print('DEBUG: Created test image at: ${testImage.path}');
      return [testImage];
    } catch (e) {
      print('DEBUG: Error creating test image: $e');
      return [];
    }
  }

  // Validate image files before adding them
  Future<List<File>> validateImages(List<File> imageFiles) async {
    List<File> validImages = [];    
    
    for (File imageFile in imageFiles) {
      try {
        // Check if file exists
        if (!await imageFile.exists()) {
          print('DEBUG: Image file does not exist: ${imageFile.path}');
          continue;
        }
        
        // Try to read the file to check if it's a valid image
        List<int> bytes = await imageFile.readAsBytes();
        if (bytes.length < 10) {
          print('DEBUG: Image file too small: ${imageFile.path}');
          continue;
        }
        
        // Check if it's a valid image format (basic check)
        if (bytes.length > 2) {
          // Check for common image file signatures
          bool isValidImage = false;
          
          // PNG signature
          if (bytes.length >= 8 && bytes[0] == 0x89 && bytes[1] == 0x50 && 
              bytes[2] == 0x4E && bytes[3] == 0x47) {
            isValidImage = true;
          }
          // JPEG signature
          else if (bytes.length >= 2 && bytes[0] == 0xFF && bytes[1] == 0xD8) {
            isValidImage = true;
          }
          // GIF signature
          else if (bytes.length >= 6 && bytes[0] == 0x47 && bytes[1] == 0x49 && 
                   bytes[2] == 0x46) {
            isValidImage = true;
          }
          
          if (isValidImage) {
            validImages.add(imageFile);
            print('DEBUG: Valid image added: ${imageFile.path}');
          } else {
            print('DEBUG: Invalid image format: ${imageFile.path}');
          }
        }
      } catch (e) {
        print('DEBUG: Error validating image ${imageFile.path}: $e');
      }
    }
    
    return validImages;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(50),
        child: AppBar(
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: GlobalVariables.appBarGradient,
            ),
          ),
          title: const Text(
            'Add Product',
            style: TextStyle(
              color: Colors.black,
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Form(
          key: _addProductFormKey,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: Column(
              children: [
                const SizedBox(height: 20),
                images.isNotEmpty
                    ? Column(
                        children: [
                          FlutterCarousel(
                            items: images.map(
                              (i) {
                                return Stack(
                                  children: [
                                    Image.file(
                                      i,
                                      fit: BoxFit.cover,
                                      height: 200,
                                      width: double.infinity,
                                      errorBuilder: (context, error, stackTrace) {
                                        print('DEBUG: Error loading image: $error');
                                        return Container(
                                          height: 200,
                                          width: double.infinity,
                                          color: Colors.grey[300],
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.error_outline,
                                                size: 50,
                                                color: Colors.red,
                                              ),
                                              const SizedBox(height: 10),
                                              Text(
                                                'Invalid Image',
                                                style: TextStyle(
                                                  color: Colors.red,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              const SizedBox(height: 5),
                                              Text(
                                                'Tap to remove',
                                                style: TextStyle(
                                                  color: Colors.grey[600],
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            images.remove(i);
                                          });
                                          showSnackBar(context, 'Image removed');
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: Colors.red,
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: const Icon(
                                            Icons.close,
                                            color: Colors.white,
                                            size: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ).toList(),
                            options: CarouselOptions(
                              viewportFraction: 1,
                              height: 200,
                              enableInfiniteScroll: false,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${images.length} image(s) selected',
                                style: TextStyle(
                                  color: GlobalVariables.textSecondary,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 20),
                              TextButton.icon(
                                onPressed: selectImages,
                                icon: const Icon(Icons.add_photo_alternate),
                                label: const Text('Add More'),
                                style: TextButton.styleFrom(
                                  foregroundColor: GlobalVariables.primaryOrange,
                                ),
                              ),
                            ],
                          ),
                        ],
                      )
                    : GestureDetector(
                        onTap: selectImages,
                        child: DottedBorder(
                          borderType: BorderType.RRect,
                          radius: const Radius.circular(10),
                          dashPattern: const [10, 4],
                          strokeCap: StrokeCap.round,
                          color: GlobalVariables.primaryOrange,
                          child: Container(
                            width: double.infinity,
                            height: 150,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: Colors.grey.shade50,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_photo_alternate_outlined,
                                  size: 50,
                                  color: GlobalVariables.primaryOrange,
                                ),
                                const SizedBox(height: 15),
                                Text(
                                  'Select Product Images',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: GlobalVariables.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Tap to choose images from gallery',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: GlobalVariables.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: GlobalVariables.primaryOrange.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: Text(
                                    'Multiple images allowed',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: GlobalVariables.primaryOrange,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                const SizedBox(height: 30),
                CustomTextField(
                  controller: productNameController,
                  hintText: 'Product Name',
                ),
                const SizedBox(height: 10),
                CustomTextField(
                  controller: descriptionController,
                  hintText: 'Description',
                  maxLines: 7,
                ),
                const SizedBox(height: 10),
                CustomTextField(
                  controller: priceController,
                  hintText: 'Price',
                ),
                const SizedBox(height: 10),
                CustomTextField(
                  controller: quantityController,
                  hintText: 'Quantity',
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: DropdownButton(
                    value: category,
                    icon: const Icon(Icons.keyboard_arrow_down),
                    items: productCategories.map((String item) {
                      return DropdownMenuItem(
                        value: item,
                        child: Text(item),
                      );
                    }).toList(),
                    onChanged: (String? newVal) {
                      setState(() {
                        category = newVal!;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 10),
                CustomButton(
                  text: 'Sell',
                  onTap: sellProduct,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
