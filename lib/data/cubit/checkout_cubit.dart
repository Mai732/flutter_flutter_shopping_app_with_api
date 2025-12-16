
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_shopping_app_with_api/data/cubit/checkout_state.dart';

class CheckoutCubit extends Cubit<CheckoutState> {
  CheckoutCubit() : super(CheckoutInitialState());

  String _selectedPaymentMethod = 'cash'; 
  final Map<String, dynamic> _paymentInfo = {
    'cardNumber': '',
    'expiryDate': '',
    'cvv': '',
    'cardHolder': '',
  };

  // Set payment method
  void setPaymentMethod(String method) {
    _selectedPaymentMethod = method;
    emit(CheckoutInitialState()); // Reset state when method changes
  }

  String get selectedPaymentMethod => _selectedPaymentMethod;

  // 1) VALIDATION - Make sure of payment info
  void validatePaymentInfo(Map<String, String> paymentData) {
    emit(CheckoutLoadingState());
    
    try {
      // If cash on delivery, no validation needed
      if (_selectedPaymentMethod == 'cash') {
        emit(CheckoutValidationState(isValid: true));
        return;
      }

      // For card payment, validate all fields
      _paymentInfo['cardNumber'] = paymentData['cardNumber'] ?? '';
      _paymentInfo['expiryDate'] = paymentData['expiryDate'] ?? '';
      _paymentInfo['cvv'] = paymentData['cvv'] ?? '';
      _paymentInfo['cardHolder'] = paymentData['cardHolder'] ?? '';

      // Validate card number
      if (!_isValidCardNumber(_paymentInfo['cardNumber'])) {
        emit(CheckoutValidationState(
          isValid: false,
          errorMessage: 'Invalid card number'
        ));
        return;
      }

      // Validate expiry date
      if (!_isValidExpiryDate(_paymentInfo['expiryDate'])) {
        emit(CheckoutValidationState(
          isValid: false,
          errorMessage: 'Invalid expiry date. Use MM/YY format'
        ));
        return;
      }

      // Validate CVV
      if (!_isValidCVV(_paymentInfo['cvv'])) {
        emit(CheckoutValidationState(
          isValid: false,
          errorMessage: 'Invalid CVV. Must be 3 or 4 digits'
        ));
        return;
      }

      // Validate card holder name
      if (_paymentInfo['cardHolder'].trim().isEmpty) {
        emit(CheckoutValidationState(
          isValid: false,
          errorMessage: 'Card holder name is required'
        ));
        return;
      }

      // All validations passed
      emit(CheckoutValidationState(isValid: true));
      
    } catch (e) {
      emit(CheckoutErrorState('Validation failed: ${e.toString()}'));
    }
  }

  // 2) PROCESS PAYMENT & SEND CONFIRMATION
  void processPayment(double totalAmount, String userEmail, Map<String, String> shippingInfo) async {
    emit(CheckoutLoadingState());
    
    try {
      if (_selectedPaymentMethod == 'card') {
        // Process card payment with steps
        emit(CheckoutProcessingState(progress: 0.2));
        await Future.delayed(const Duration(milliseconds: 500));

        emit(CheckoutProcessingState(progress: 0.5));
        await Future.delayed(const Duration(milliseconds: 500));

        // Simulate API call to payment gateway
        final paymentResult = await _simulateCardPayment(totalAmount);
        
        emit(CheckoutProcessingState(progress: 0.8));
        await Future.delayed(const Duration(milliseconds: 500));

        if (!paymentResult['success']) {
          emit(CheckoutErrorState(paymentResult['message'] ?? 'Payment failed'));
          return;
        }
      } else {
        // Cash on delivery - just simulate processing
        emit(CheckoutProcessingState(progress: 0.5));
        await Future.delayed(const Duration(milliseconds: 1000));
      }

      // Generate order ID
      final orderId = 'ORD${DateTime.now().millisecondsSinceEpoch}';
      
      // Send confirmation
      final confirmationMessage = await _sendConfirmation(
        orderId, 
        totalAmount, 
        userEmail,
        shippingInfo,
        _selectedPaymentMethod
      );

      emit(CheckoutProcessingState(progress: 1.0));
      await Future.delayed(const Duration(milliseconds: 300));

      // Success state
      emit(CheckoutSuccessState(
        orderId: orderId,
        confirmationMessage: confirmationMessage,
        totalAmount: totalAmount,
        paymentMethod: _selectedPaymentMethod,
      ));
      
      print('✅ Order processed successfully: $orderId, Method: $_selectedPaymentMethod');
      
    } catch (e) {
      emit(CheckoutErrorState('Payment processing failed: ${e.toString()}'));
      print('❌ Payment error: $e');
    }
  }

  // Reset to initial state
  void resetCheckout() {
    _selectedPaymentMethod = 'cash';
    emit(CheckoutInitialState());
  }

  // Validation helper methods
  bool _isValidCardNumber(String cardNumber) {
    final cleaned = cardNumber.replaceAll(RegExp(r'\s+'), '');
    if (cleaned.length < 13 || cleaned.length > 19) return false;
    
    // Simple Luhn algorithm implementation
    int sum = 0;
    bool isEven = false;
    
    for (int i = cleaned.length - 1; i >= 0; i--) {
      int digit = int.parse(cleaned[i]);
      
      if (isEven) {
        digit *= 2;
        if (digit > 9) digit -= 9;
      }
      
      sum += digit;
      isEven = !isEven;
    }
    
    return sum % 10 == 0;
  }

  bool _isValidExpiryDate(String expiryDate) {
    final regex = RegExp(r'^(0[1-9]|1[0-2])\/([0-9]{2})$');
    if (!regex.hasMatch(expiryDate)) return false;
    
    final parts = expiryDate.split('/');
    final month = int.parse(parts[0]);
    final year = int.parse('20${parts[1]}');
    
    final now = DateTime.now();
    final expiry = DateTime(year, month + 1); // Last day of expiry month
    
    return expiry.isAfter(now);
  }

  bool _isValidCVV(String cvv) {
    final cleaned = cvv.replaceAll(RegExp(r'[^0-9]'), '');
    return cleaned.length == 3 || cleaned.length == 4;
  }

  // Simulate card payment gateway call
  Future<Map<String, dynamic>> _simulateCardPayment(double amount) async {
    await Future.delayed(const Duration(seconds: 2));
    
    // Simulate successful payment 90% of the time
    final random = DateTime.now().millisecond % 10;
    
    if (random < 9) {
      return {
        'success': true,
        'transactionId': 'TXN${DateTime.now().millisecondsSinceEpoch}',
        'message': 'Payment processed successfully'
      };
    } else {
      return {
        'success': false,
        'message': 'Card declined. Please try another payment method.'
      };
    }
  }

  // Send confirmation to user
  Future<String> _sendConfirmation(
    String orderId, 
    double amount, 
    String userEmail,
    Map<String, String> shippingInfo,
    String paymentMethod
  ) async {
    await Future.delayed(const Duration(seconds: 1));
    
    final paymentMethodText = paymentMethod == 'cash' ? 'Cash on Delivery' : 'Credit/Debit Card';
    final address = '${shippingInfo['address']}, ${shippingInfo['city']}, ${shippingInfo['zipCode']}';
    
    final message = '''
🎉 Order Confirmed!

Order ID: $orderId
Amount: \$${amount.toStringAsFixed(2)}
Payment Method: $paymentMethodText
Shipping Address: $address

${paymentMethod == 'cash' ? 
  'Please have cash ready when your order arrives.' : 
  'Payment processed successfully. Your order will be shipped soon.'}

A confirmation has been sent to: $userEmail

Thank you for shopping with us!
''';
    
    print('📧 Confirmation sent: $message');
    return message;
  }
}