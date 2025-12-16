import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_shopping_app_with_api/constants/color.dart';
import 'package:flutter_shopping_app_with_api/data/cubit/cart_cubit.dart';
import 'package:flutter_shopping_app_with_api/data/cubit/checkout_cubit.dart';
import 'package:flutter_shopping_app_with_api/data/cubit/checkout_state.dart';

class CheckoutScreen extends StatefulWidget {
  final double totalAmount;
  final int itemCount;

  const CheckoutScreen({
    super.key,
    required this.totalAmount,
    required this.itemCount,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _zipCodeController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  
  // Payment fields (only for card payment)
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _expiryDateController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();
  final TextEditingController _cardHolderController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _zipCodeController.dispose();
    _countryController.dispose();
    _cardNumberController.dispose();
    _expiryDateController.dispose();
    _cvvController.dispose();
    _cardHolderController.dispose();
    super.dispose();
  }

  void _processOrder() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      // Get shipping info
      final shippingInfo = {
        'fullName': _fullNameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'address': _addressController.text.trim(),
        'city': _cityController.text.trim(),
        'zipCode': _zipCodeController.text.trim(),
        'country': _countryController.text.trim(),
      };

      // Get payment info
      final paymentData = {
        'cardNumber': _cardNumberController.text.trim(),
        'expiryDate': _expiryDateController.text.trim(),
        'cvv': _cvvController.text.trim(),
        'cardHolder': _cardHolderController.text.trim(),
      };

      print('🔄 Processing order with payment method: ${context.read<CheckoutCubit>().selectedPaymentMethod}');
      
      // Validate and process payment
      context.read<CheckoutCubit>().validatePaymentInfo(paymentData);
    } else {
      print('❌ Form validation failed');
    }
  }

  // Card validation methods
  String? _validateCardNumber(String? value) {
    final method = context.read<CheckoutCubit>().selectedPaymentMethod;
    if (method == 'cash') return null;
    
    if (value == null || value.isEmpty) {
      return 'Card number is required';
    }
    final cleaned = value.replaceAll(RegExp(r'\s+'), '');
    if (cleaned.length < 13 || cleaned.length > 19) {
      return 'Invalid card number';
    }
    return null;
  }

  String? _validateExpiryDate(String? value) {
    final method = context.read<CheckoutCubit>().selectedPaymentMethod;
    if (method == 'cash') return null;
    
    if (value == null || value.isEmpty) {
      return 'Expiry date is required';
    }
    final regex = RegExp(r'^(0[1-9]|1[0-2])\/([0-9]{2})$');
    if (!regex.hasMatch(value)) {
      return 'Use MM/YY format';
    }
    return null;
  }

  String? _validateCVV(String? value) {
    final method = context.read<CheckoutCubit>().selectedPaymentMethod;
    if (method == 'cash') return null;
    
    if (value == null || value.isEmpty) {
      return 'CVV is required';
    }
    if (value.length < 3 || value.length > 4) {
      return 'CVV must be 3 or 4 digits';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Checkout',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocConsumer<CheckoutCubit, CheckoutState>(
        listener: (context, state) {
          print('🔔 Checkout State Changed: ${state.runtimeType}');
          
          if (state is CheckoutValidationState && state.isValid) {
            print('✅ Validation passed, processing payment...');
            // If validation passed, process payment
            final shippingInfo = {
              'fullName': _fullNameController.text.trim(),
              'email': _emailController.text.trim(),
              'phone': _phoneController.text.trim(),
              'address': _addressController.text.trim(),
              'city': _cityController.text.trim(),
              'zipCode': _zipCodeController.text.trim(),
              'country': _countryController.text.trim(),
            };
            
            context.read<CheckoutCubit>().processPayment(
              widget.totalAmount, 
              _emailController.text.trim(),
              shippingInfo
            );
          }
          
          if (state is CheckoutSuccessState) {
            setState(() {
              _isLoading = false;
            });
            print('🎉 Order successful!');
            _showSuccessDialog(state);
          }
          
          if (state is CheckoutErrorState) {
            setState(() {
              _isLoading = false;
            });
            print('❌ Order failed: ${state.errorMessage}');
            _showErrorDialog(state.errorMessage);
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(15.w),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Order Summary
                    _buildOrderSummary(),
                    SizedBox(height: 25.h),
                    
                    // Payment Method Selection
                    _buildPaymentMethodSection(),
                    SizedBox(height: 20.h),
                    
                    // Card Payment Form (only show if card selected)
                    if (context.read<CheckoutCubit>().selectedPaymentMethod == 'card')
                      _buildCardPaymentForm(state),
                    
                    // Shipping Information
                    _buildShippingForm(),
                    SizedBox(height: 30.h),
                    
                    // Processing Indicator
                    if (state is CheckoutProcessingState) 
                      _buildProcessingIndicator(state),
                    
                    // Checkout Button
                    _buildCheckoutButton(state),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderSummary() {
    final totalWithFees = widget.totalAmount + 5.99 + (widget.totalAmount * 0.08);
    
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 8.r,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Summary',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 15.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Items (${widget.itemCount})',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.grey.shade600,
                ),
              ),
              Text(
                '\$${widget.totalAmount.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Shipping',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.grey.shade600,
                ),
              ),
              Text(
                '\$5.99',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tax',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.grey.shade600,
                ),
              ),
              Text(
                '\$${(widget.totalAmount * 0.08).toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          const Divider(color: Colors.grey),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              Text(
                '\$${totalWithFees.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodSection() {
    return BlocBuilder<CheckoutCubit, CheckoutState>(
      builder: (context, state) {
        final selectedMethod = context.read<CheckoutCubit>().selectedPaymentMethod;
        
        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(15.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.shade300,
                blurRadius: 8.r,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Payment Method',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 15.h),
              
              // Cash on Delivery Option
              _buildPaymentOption(
                title: 'Cash on Delivery',
                subtitle: 'Pay when you receive your order',
                icon: Icons.money,
                isSelected: selectedMethod == 'cash',
                onTap: () => context.read<CheckoutCubit>().setPaymentMethod('cash'),
              ),
              SizedBox(height: 15.h),
              
              // Card Payment Option
              _buildPaymentOption(
                title: 'Credit/Debit Card',
                subtitle: 'Pay securely with your card',
                icon: Icons.credit_card,
                isSelected: selectedMethod == 'card',
                onTap: () => context.read<CheckoutCubit>().setPaymentMethod('card'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPaymentOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(15.w),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.shade50 : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey.shade300,
            width: 2.w,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40.w,
              height: 40.h,
              decoration: BoxDecoration(
                color: isSelected ? Colors.blue : Colors.grey,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 20.w),
            ),
            SizedBox(width: 15.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: Colors.green, size: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildCardPaymentForm(CheckoutState state) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(15.w),
      margin: EdgeInsets.only(bottom: 20.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 8.r,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Card Information',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 15.h),
          
          // Card Number
          _buildPaymentField(
            controller: _cardNumberController,
            label: 'Card Number',
            hintText: '1234 5678 9012 3456',
            icon: Icons.credit_card,
            validator: _validateCardNumber,
            keyboardType: TextInputType.number,
          ),
          SizedBox(height: 15.h),
          
          // Expiry Date & CVV
          Row(
            children: [
              Expanded(
                child: _buildPaymentField(
                  controller: _expiryDateController,
                  label: 'Expiry Date',
                  hintText: 'MM/YY',
                  icon: Icons.calendar_today,
                  validator: _validateExpiryDate,
                ),
              ),
              SizedBox(width: 15.w),
              Expanded(
                child: _buildPaymentField(
                  controller: _cvvController,
                  label: 'CVV',
                  hintText: '123',
                  icon: Icons.lock,
                  validator: _validateCVV,
                  keyboardType: TextInputType.number,
                  isSensitive: true,
                ),
              ),
            ],
          ),
          SizedBox(height: 15.h),
          
          // Card Holder Name
          _buildPaymentField(
            controller: _cardHolderController,
            label: 'Card Holder Name',
            hintText: 'visa',
            icon: Icons.person,
            validator: (value) {
              final method = context.read<CheckoutCubit>().selectedPaymentMethod;
              if (method == 'cash') return null;
              if (value == null || value.isEmpty) {
                return 'Card holder name is required';
              }
              return null;
            },
          ),
          
          // Validation Error
          if (state is CheckoutValidationState && !state.isValid)
            Padding(
              padding: EdgeInsets.only(top: 10.h),
              child: Text(
                state.errorMessage ?? 'Validation failed',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 14.sp,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPaymentField({
    required TextEditingController controller,
    required String label,
    required String hintText,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    bool isSensitive = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade700,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: TextFormField(
            controller: controller,
            validator: validator,
            keyboardType: keyboardType,
            obscureText: isSensitive,
            decoration: InputDecoration(
              hintText: hintText,
              prefixIcon: Icon(icon, color: Colors.grey.shade600),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildShippingForm() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(15.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 8.r,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Shipping Information',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 15.h),
          _buildFormField(
            controller: _fullNameController,
            label: 'Full Name',
            hintText: 'Enter your full name',
            icon: Icons.person,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your full name';
              }
              return null;
            },
          ),
          SizedBox(height: 15.h),
          _buildFormField(
            controller: _emailController,
            label: 'Email Address',
            hintText: 'Enter your email',
            icon: Icons.email,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your email';
              }
              if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                return 'Please enter a valid email';
              }
              return null;
            },
          ),
          SizedBox(height: 15.h),
          _buildFormField(
            controller: _phoneController,
            label: 'Phone Number',
            hintText: 'Enter your phone number',
            icon: Icons.phone,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your phone number';
              }
              return null;
            },
          ),
          SizedBox(height: 15.h),
          _buildFormField(
            controller: _addressController,
            label: 'Street Address',
            hintText: 'Enter your street address',
            icon: Icons.home,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your address';
              }
              return null;
            },
          ),
          SizedBox(height: 15.h),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: _buildFormField(
                  controller: _cityController,
                  label: 'City',
                  hintText: 'Enter city',
                  icon: Icons.location_city,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter city';
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(width: 15.w),
              Expanded(
                flex: 1,
                child: _buildFormField(
                  controller: _zipCodeController,
                  label: 'ZIP Code',
                  hintText: 'ZIP',
                  icon: Icons.markunread_mailbox,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter ZIP code';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: 15.h),
          _buildFormField(
            controller: _countryController,
            label: 'Country',
            hintText: 'Enter country',
            icon: Icons.public,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter country';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required String hintText,
    required IconData icon,
    required String? Function(String?) validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade700,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: TextFormField(
            controller: controller,
            validator: validator,
            decoration: InputDecoration(
              hintText: hintText,
              prefixIcon: Icon(icon, color: Colors.grey.shade600),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProcessingIndicator(CheckoutProcessingState state) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(15.w),
      margin: EdgeInsets.only(bottom: 15.h),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        children: [
          Text(
            'Processing Order...',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade800,
            ),
          ),
          SizedBox(height: 10.h),
          LinearProgressIndicator(
            value: state.progress,
            backgroundColor: Colors.blue.shade100,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade600),
          ),
          SizedBox(height: 8.h),
          Text(
            '${(state.progress * 100).toInt()}%',
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.blue.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckoutButton(CheckoutState state) {
    final totalWithFees = widget.totalAmount + 5.99 + (widget.totalAmount * 0.08);
    
    final isLoading = state is CheckoutLoadingState || 
                     state is CheckoutProcessingState ||
                     _isLoading;
    
    return SizedBox(
      width: double.infinity,
      height: 50.h,
      child: ElevatedButton(
        onPressed: isLoading ? null : _processOrder,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.r),
          ),
        ),
        child: isLoading
            ? SizedBox(
                width: 20.w,
                height: 20.h,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                'Place Order - \$${totalWithFees.toStringAsFixed(2)}',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  void _showSuccessDialog(CheckoutSuccessState state) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(
          'Order Confirmed! 🎉',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                state.confirmationMessage,
                style: TextStyle(fontSize: 14.sp),
              ),
              SizedBox(height: 15.h),
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.receipt, color: Colors.green),
                    SizedBox(width: 8.w),
                    Text(
                      'Order ID: ${state.orderId}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
              // Clear cart after successful order
              context.read<CartCubit>().clearCart();
            },
            child: Text(
              'Back to Home',
              style: TextStyle(fontSize: 16.sp),
            ),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String errorMessage) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Payment Failed',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: Colors.red,
          ),
        ),
        content: Text(errorMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}