import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:tutorial/common/layout/default_layout.dart';
import 'package:tutorial/product/component/product_card.dart';
import 'package:tutorial/product/model/restaurant_product_model.dart';
import 'package:tutorial/restaurant/component/restaurant_card.dart';
import 'package:tutorial/restaurant/model/restaurant_detail_model.dart';
import 'package:tutorial/restaurant/model/restaurant_model.dart';
import 'package:tutorial/restaurant/provider/restaurant_provider.dart';

class RestaurantDetailScreen extends ConsumerStatefulWidget {
  final String id;
  final String name;

  const RestaurantDetailScreen({required this.id, required this.name, Key? key})
    : super(key: key);

  @override
  ConsumerState<RestaurantDetailScreen> createState() =>
      _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState
    extends ConsumerState<RestaurantDetailScreen> {
  @override
  void initState() {
    super.initState();

    ref.read(restaurantProvider.notifier).getDetail(id: widget.id);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(restaurantDetailProvider(widget.id));

    if (state == null) {
      return DefaultLayout(child: Center(child: CircularProgressIndicator()));
    }

    return DefaultLayout(
      title: widget.name,
      child: CustomScrollView(
        slivers: [
          renderTop(model: state),
          renderLabel(),
          renderLoading(model: state),
        ],
      ),
    );
  }

  SliverToBoxAdapter renderTop({required RestaurantModel model}) {
    return SliverToBoxAdapter(
      child: RestaurantCard.fromModel(model: model, isDetail: true),
    );
  }

  SliverPadding renderLabel() {
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: 16.0),
      sliver: SliverToBoxAdapter(
        child: Text(
          '메뉴',
          style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  SliverPadding renderLoading({
    required RestaurantModel? model,
  }) {
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: 16.0),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
              (context, index) {
            if (model is RestaurantDetailModel) {
              final productModel = model.products[index];
              return Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: ProductCard.fromModel(model: productModel),
              );
            } else {
              return Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: Skeletonizer(
                  enabled: true,
                  child: Container(
                    height: 100, // 원하는 스켈레톤 높이
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              );
            }
          },
          childCount: model is RestaurantDetailModel ? model.products.length : 5,
          // model 없거나 로딩 시에는 예를 들어 5개 스켈레톤 아이템 표시
        ),
      ),
    );
  }


  SliverPadding renderProducts({
    required List<RestaurantProductModel> products,
  }) {
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: 16.0),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          final model = products[index];
          return Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: ProductCard.fromModel(model: model),
          );
        }, childCount: products.length),
      ),
    );
  }
}
