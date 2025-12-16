// data/cubit/checkout_state.dart
abstract class CheckoutState {}

class CheckoutInitialState extends CheckoutState {}

class CheckoutLoadingState extends CheckoutState {}

class CheckoutValidationState extends CheckoutState {
  final bool isValid;
  final String? errorMessage;
  
  CheckoutValidationState({required this.isValid, this.errorMessage});
}

class CheckoutProcessingState extends CheckoutState {
  final double progress;
  
  CheckoutProcessingState({required this.progress});
}

class CheckoutSuccessState extends CheckoutState {
  final String orderId;
  final String confirmationMessage;
  final double totalAmount;
  final String paymentMethod;
  
  CheckoutSuccessState({
    required this.orderId,
    required this.confirmationMessage,
    required this.totalAmount,
    required this.paymentMethod,
  });
}

class CheckoutErrorState extends CheckoutState {
  final String errorMessage;
  
  CheckoutErrorState(this.errorMessage);
}