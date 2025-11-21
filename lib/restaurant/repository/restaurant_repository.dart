import 'package:dio/dio.dart' hide Headers;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:retrofit/retrofit.dart';
import 'package:tutorial/common/const/data.dart';
import 'package:tutorial/common/dio/dio.dart';
import 'package:tutorial/common/model/cursor_pagination_model.dart';
import 'package:tutorial/common/model/pagination_params.dart';
import 'package:tutorial/restaurant/model/restaurant_detail_model.dart';
import 'package:tutorial/restaurant/model/restaurant_model.dart';

part 'restaurant_repository.g.dart';

final restaurantRepositoryProvider = Provider<RestaurantRepository>((ref) {
  final dio = ref.watch(dioProvider);

  final repository = RestaurantRepository(
    dio,
    baseUrl: 'http://$ip/restaurant',
  );

  return repository;
});

@RestApi()
abstract class RestaurantRepository {
  factory RestaurantRepository(Dio dio, {String baseUrl}) =
      _RestaurantRepository;

  @GET('/')
  @Headers({'accessToken': true})
  Future<CursorPagination<RestaurantModel>> paginate({
    @Queries() PaginationParams? paginationParams = const PaginationParams(),
  });

  @GET('/{id}')
  @Headers({'accessToken': true})
  Future<RestaurantDetailModel> getRestaurantDetail({
    @Path() required String id,
  });
}
