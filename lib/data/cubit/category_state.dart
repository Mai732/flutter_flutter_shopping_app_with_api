abstract class CategoryState {}

class CategoryInitState extends CategoryState {}

class CategoryLoadingState extends CategoryState {}

class CategorySuccessState extends CategoryState {
  final List<Map<String, dynamic>> categories;
  
  CategorySuccessState(this.categories);
}

class CategoryErrorState extends CategoryState {
  final String errorMessage;
  
  CategoryErrorState(this.errorMessage);
}