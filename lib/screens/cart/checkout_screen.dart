import 'package:flutter/material.dart';
import 'package:uts_kelompok1/screens/reviews/write_review_screen.dart';

enum PaymentMethod { cod, creditCard }

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({Key? key}) : super(key: key);

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _currentStep = 0;
  PaymentMethod _selectedPaymentMethod = PaymentMethod.creditCard;
  bool _saveShippingAddress = false;
  bool _savePaymentAddress = false;

  final TextEditingController _fullNameController =
      TextEditingController(text: 'Samuel Witwicky');
  final TextEditingController _emailController =
      TextEditingController(text: 'info@example.com');
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _zipController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _cardHolderController =
      TextEditingController(text: 'Samuel Witwicky');
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _monthYearController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();
  final TextEditingController _codAddressController = TextEditingController();

  String _shippingCountry = 'USA';
  String? _paymentCountry;

  final List<String> _countries = const [
    'USA',
    'Canada',
    'United Kingdom',
    'Australia',
  ];

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _zipController.dispose();
    _cityController.dispose();
    _cardHolderController.dispose();
    _cardNumberController.dispose();
    _monthYearController.dispose();
    _cvvController.dispose();
    _codAddressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FBF9),
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStepper(),
            const SizedBox(height: 28),
            if (_currentStep == 0)
              _buildShippingStep()
            else
              _buildPaymentStep(),
            const SizedBox(height: 40),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomAction(context),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      leadingWidth: 72,
      leading: Padding(
        padding: const EdgeInsets.only(left: 18, top: 8, bottom: 8),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE5E7EB), width: 1.4),
            ),
            child: const Icon(Icons.arrow_back, color: Color(0xFF2C3E50)),
          ),
        ),
      ),
      title: const Text(
        'Checkout',
        style: TextStyle(
          color: Color(0xFF1F2937),
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, thickness: 1, color: Color(0xFFE5E7EB)),
      ),
    );
  }

  Widget _buildStepper() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildStepCircle(isActive: true, isCompleted: _currentStep == 1),
            Expanded(
              child: Container(
                height: 2,
                color: _currentStep == 1
                    ? const Color(0xFF39B54A)
                    : const Color(0xFFE5E7EB),
              ),
            ),
            _buildStepCircle(isActive: _currentStep == 1, isCompleted: false),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Text(
              'Shipping Address',
              style: const TextStyle(
                color: Color(0xFF39B54A),
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Payment Method',
              style: TextStyle(
                color: _currentStep == 1
                    ? const Color(0xFF39B54A)
                    : const Color(0xFF94A3B8),
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStepCircle({required bool isActive, required bool isCompleted}) {
    final Color borderColor = isActive || isCompleted
        ? const Color(0xFF39B54A)
        : const Color(0xFFC7CED6);
    final Color fillColor = isCompleted
        ? const Color(0xFF39B54A)
        : isActive
            ? Colors.white
            : Colors.white;
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: fillColor,
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 3),
      ),
    );
  }

  Widget _buildShippingStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabeledField(
          label: 'Full Name',
          controller: _fullNameController,
          hint: 'Enter your full name',
        ),
        const SizedBox(height: 18),
        _buildLabeledField(
          label: 'Email Address',
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 18),
        _buildLabeledField(
          label: 'Phone',
          controller: _phoneController,
          hint: 'Enter your phone number',
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: _buildLabeledField(
                label: 'Zip Code',
                controller: _zipController,
                hint: 'Enter here',
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildLabeledField(
                label: 'City',
                controller: _cityController,
                hint: 'Enter here',
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _buildDropdownField(
          label: 'Country',
          value: _shippingCountry,
          onChanged: (value) {
            if (value == null) return;
            setState(() => _shippingCountry = value);
          },
        ),
        const SizedBox(height: 12),
        _buildSaveAddressCheckbox(
          value: _saveShippingAddress,
          onChanged: (value) {
            setState(() => _saveShippingAddress = value ?? false);
          },
        ),
      ],
    );
  }

  Widget _buildPaymentStep() {
    final bool useCreditCard =
        _selectedPaymentMethod == PaymentMethod.creditCard;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _buildPaymentChip(PaymentMethod.cod, 'COD')),
            const SizedBox(width: 12),
            Expanded(
                child:
                    _buildPaymentChip(PaymentMethod.creditCard, 'Credit Card')),
          ],
        ),
        const SizedBox(height: 24),
        if (useCreditCard) ...[
          SizedBox(
            height: 170,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 2,
              separatorBuilder: (_, __) => const SizedBox(width: 16),
              itemBuilder: (context, index) {
                final bool isPrimary = index == 0;
                return _buildCreditCardPreview(isPrimary: isPrimary);
              },
            ),
          ),
          const SizedBox(height: 26),
          _buildLabeledField(
            label: 'Card Holder Name',
            controller: _cardHolderController,
            hint: 'Enter here',
          ),
          const SizedBox(height: 18),
          _buildLabeledField(
            label: 'Card Number',
            controller: _cardNumberController,
            hint: '1234 5678 9101 1121',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _buildLabeledField(
                  label: 'Month/Year',
                  controller: _monthYearController,
                  hint: 'Enter here',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildLabeledField(
                  label: 'CVV',
                  controller: _cvvController,
                  hint: 'Enter here',
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _buildDropdownField(
            label: 'Country',
            value: _paymentCountry,
            hint: 'Choose your country',
            onChanged: (value) {
              setState(() => _paymentCountry = value);
            },
          ),
          const SizedBox(height: 12),
          _buildSaveAddressCheckbox(
            value: _savePaymentAddress,
            onChanged: (value) {
              setState(() => _savePaymentAddress = value ?? false);
            },
          ),
        ] else ...[
          _buildLabeledField(
            label: 'Address',
            controller: _codAddressController,
            hint: 'Address',
          ),
          const SizedBox(height: 24),
        ],
      ],
    );
  }

  Widget _buildPaymentChip(PaymentMethod method, String label) {
    final bool selected = _selectedPaymentMethod == method;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedPaymentMethod = method);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF39B54A) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: const Color(0xFF39B54A),
            width: selected ? 0 : 1.6,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : const Color(0xFF39B54A),
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
          ),
        ),
      ),
    );
  }

  Widget _buildCreditCardPreview({required bool isPrimary}) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 220,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              colors: isPrimary
                  ? const [Color(0xFF5D2EFF), Color(0xFF3A0CA3)]
                  : const [Color(0xFF0391BF), Color(0xFF0277BD)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Credit Card',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Container(
                    width: 32,
                    height: 18,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  const Text(
                    '\$45,662',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    '**** **** **** 1234',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 15,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (isPrimary)
          Positioned(
            right: 16,
            bottom: -12,
            child: Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child:
                  const Icon(Icons.check, color: Color(0xFF39B54A), size: 22),
            ),
          ),
      ],
    );
  }

  Widget _buildLabeledField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    String? hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF111827),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: _inputDecoration(hint: hint),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    ValueChanged<String?>? onChanged,
    String? hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF111827),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          items: _countries
              .map(
                (country) => DropdownMenuItem<String>(
                  value: country,
                  child: Text(country),
                ),
              )
              .toList(),
          onChanged: onChanged,
          decoration: _inputDecoration(hint: hint ?? 'Select country'),
          icon: const Icon(Icons.expand_more, color: Color(0xFF39B54A)),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({String? hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFFC4C4C4), fontSize: 14),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0xFF39B54A)),
      ),
    );
  }

  Widget _buildSaveAddressCheckbox({
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 24,
          height: 24,
          child: Checkbox(
            value: value,
            onChanged: onChanged,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            side: const BorderSide(color: Color(0xFF39B54A), width: 1.4),
            activeColor: const Color(0xFF39B54A),
            checkColor: Colors.white,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Text(
            'Save shipping address',
            style: TextStyle(
              color: Color(0xFF1F2937),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomAction(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5E7EB), width: 1)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: () {
            if (_currentStep == 0) {
              setState(() => _currentStep = 1);
            } else {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const WriteReviewScreen()),
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF39B54A),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          child: const Text('NEXT'),
        ),
      ),
    );
  }
}
