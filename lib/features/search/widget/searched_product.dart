import 'package:flutter_application_1/common/widgets/enhanced_product_card.dart';
import 'package:flutter_application_1/common/widgets/stars.dart';
import 'package:flutter_application_1/features/product_details/screens/product_details_screen.dart';
import 'package:flutter_application_1/models/product.dart';
import 'package:flutter/material.dart';

class SearchedProduct extends StatelessWidget {
  final Product product;
  const SearchedProduct({
    Key? key,
    required this.product,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double totalRating = 0;
    for (int i = 0; i < product.rating!.length; i++) {
      totalRating += product.rating![i].rating;
    }
    double avgRating = 0;
    if (totalRating != 0) {
      avgRating = totalRating / product.rating!.length;
    }

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          ProductDetailScreen.routeName,
          arguments: product,
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: EnhancedProductCard(
          product: product,
          onTap: () {
            Navigator.pushNamed(
              context,
              ProductDetailScreen.routeName,
              arguments: product,
            );
          },
          width: double.infinity,
          height: 200,
        ),
      ),
    );
  }
}
