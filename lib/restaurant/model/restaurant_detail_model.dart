import 'package:json_annotation/json_annotation.dart';
import 'package:tutorial/common/utils/data_utils.dart';
import 'package:tutorial/product/model/restaurant_product_model.dart';
import 'package:tutorial/restaurant/model/restaurant_model.dart';

part 'restaurant_detail_model.g.dart';

@JsonSerializable()
class RestaurantDetailModel extends RestaurantModel {
  final String detail;
  final List<RestaurantProductModel> products;

  RestaurantDetailModel({
    required String id,
    required String name,
    @JsonKey(
      fromJson: DataUtils.pathToUrl
    )
    required String thumbUrl,
    required List<String> tags,
    required RestaurantPriceRange priceRange,
    required double ratings,
    required int ratingsCount,
    required int deliveryTime,
    required int deliveryFee,
    required this.detail,
    required this.products,
  }) : super(
         id: id,
         name: name,
         thumbUrl: thumbUrl,
         tags: tags,
         priceRange: priceRange,
         ratings: ratings,
         ratingsCount: ratingsCount,
         deliveryTime: deliveryTime,
         deliveryFee: deliveryFee,
       );

  factory RestaurantDetailModel.fromJson(Map<String, dynamic> json) =>
      _$RestaurantDetailModelFromJson(json);
}
