import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:tutorial/common/model/cursor_pagination_model.dart';
import 'package:tutorial/common/model/pagination_params.dart';
import 'package:tutorial/restaurant/model/restaurant_model.dart';
import 'package:tutorial/restaurant/repository/restaurant_repository.dart';

final restaurantDetailProvider = Provider.family<RestaurantModel?, String>((
  ref,
  id,
) {
  final state = ref.watch(restaurantProvider);

  if (state is! CursorPagination) {
    return null;
  }

  return state.data.firstWhere((element) => element.id == id);
});

final restaurantProvider =
    StateNotifierProvider<RestaurantStateNotifier, CursorPaginationBase>((ref) {
      final repository = ref.watch(restaurantRepositoryProvider);

      final notifier = RestaurantStateNotifier(repository: repository);

      return notifier;
    });

class RestaurantStateNotifier extends StateNotifier<CursorPaginationBase> {
  final RestaurantRepository repository;

  RestaurantStateNotifier({required this.repository})
    : super(CursorPaginationLoading()) {
    paginate(); // 생성될때 함수 실행
  }

  Future<void> paginate({
    int fetchCount = 20,
    bool fetchMore =
        false, // true - 추가로 데이터를 더 가져와라, false - 새로고침 (현재 상태를 덮어씌움)
    bool forceRefetch =
        false, // true - CursorPaginationLoading(), false - 기존 데이터가 있으면 그대로 사용
  }) async {
    // 5가지 CursorPagination 상태
    // 1) CursorPagination - 정상 데이터
    // 2) CursorPaginationLoading - 데이터가 로딩중일 때
    // 3) CursorPaginationRefetching - 새로고침 중일 때
    // 4) CursorPaginationFetchingMore - 추가 데이터 요청 중일 때
    // 5) CursorPaginationError - 에러가 났을 때
    try {
      // 데이터가 더 없으면서 새로고침이 아닐 때 함수 종료
      if (state is CursorPagination && !forceRefetch) {
        final pState = state as CursorPagination;

        if (!pState.meta.hasMore) {
          return;
        }
      }

      // 이미 로딩중이거나 새로고침 중이거나 추가 데이터 요청중이면 함수 종료
      final isLoading = state is CursorPaginationLoading;
      final isRefetching = state is CursorPaginationRefetching;
      final isFetchingMore = state is CursorPaginationFetchingMore;
      if (fetchMore && (isLoading || isRefetching || isFetchingMore)) {
        return;
      }

      PaginationParams paginationParams = PaginationParams(count: fetchCount);

      if (fetchMore) {
        // 추가 데이터 요청
        final pState = state as CursorPagination;
        state = CursorPaginationFetchingMore(
          meta: pState.meta,
          data: pState.data,
        );

        paginationParams = paginationParams.copyWith(
          after: pState.data.last.id,
        );
      } else {
        // 새로고침
        if (state is CursorPagination && !forceRefetch) {
          // 기존 데이터가 있는경우 새로고침이면 기존 데이터를 보존한채로 fetch 진행
          final pState = state as CursorPagination;
          state = CursorPaginationRefetching(
            meta: pState.meta,
            data: pState.data,
          );
        } else {
          // 강제 새로고침이거나, 데이터가 없는 경우 로딩 화면 보여줌
          state = CursorPaginationLoading();
        }
      }

      final response = await repository.paginate(
        paginationParams: paginationParams,
      );

      if (state is CursorPaginationFetchingMore) {
        final pState = state as CursorPaginationFetchingMore;
        // 기존 데이터에 새로운 데이터 추가
        state = response.copyWith(data: [...pState.data, ...response.data]);
      } else {
        state = response;
      }
    } catch (e) {
      state = CursorPaginationError(message: '데이터를 불러오지 못했습니다.');
    }
  }

  void getDetail({required String id}) async {
    if (state is! CursorPagination) {
      await paginate();
    }

    if (state is! CursorPagination) {
      return;
    }

    final pState = state as CursorPagination;
    final response = await repository.getRestaurantDetail(id: id);
    state = pState.copyWith(
      data: pState.data
          .map<RestaurantModel>((e) => e.id == id ? response : e)
          .toList(),
    );
  }
}
