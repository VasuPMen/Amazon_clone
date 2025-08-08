import 'package:flutter_application_1/constants/global_variables.dart';
import 'package:flutter_carousel_widget/flutter_carousel_widget.dart';
import 'package:flutter/material.dart';

class CarouselImage extends StatelessWidget {
  const CarouselImage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FlutterCarousel(
      items: GlobalVariables.carouselImages.map(
        (i) {
          return Image.network(
            i,
            fit: BoxFit.cover,
            height: 200,
          );
        },
      ).toList(),
      options: CarouselOptions(
        viewportFraction: 1,
        height: 200,
      ),
    );
  }
}
