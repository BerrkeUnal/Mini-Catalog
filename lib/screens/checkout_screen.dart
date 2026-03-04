import 'package:flutter/material.dart';
import '../models/product.dart';

class CheckoutScreen extends StatefulWidget {
  final List<CartItem> cartItems;
  final VoidCallback onOrderComplete;

  const CheckoutScreen({
    super.key,
    required this.cartItems,
    required this.onOrderComplete,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  // Formun durumunu (hatalı mı, geçerli mi) kontrol etmek için GlobalKey kullanıyoruz
  final _formKey = GlobalKey<FormState>();

  void _processPayment() {
    // Eğer formdaki kurallar (validator) sağlanıyorsa işlem yap
    if (_formKey.currentState!.validate()) {
      _showCheckoutSuccess();
    }
  }

  void _showCheckoutSuccess() {
    showDialog(
      context: context,
      barrierDismissible: false, // Dışarı tıklayarak kapanmasını engeller
      builder: (context) {
        return TweenAnimationBuilder(
          duration: const Duration(milliseconds: 500),
          curve: Curves.elasticOut,
          tween: Tween<double>(begin: 0.5, end: 1.0),
          builder: (context, double value, child) {
            return Transform.scale(
              scale: value,
              child: AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 80,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Order Successful!',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Your devices are on the way.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      onPressed: () {
                        widget.onOrderComplete(); // Sepeti boşalt
                        // Ana ekrana kadar tüm sayfaları (Dialog, Checkout, Cart) kapatır
                        Navigator.popUntil(context, (route) => route.isFirst);
                      },
                      child: const Text('Return Home'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    double total = widget.cartItems.fold(
      0,
      (sum, item) => sum + (item.product.price * item.quantity),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Checkout',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey, // Formumuzu key'e bağladık
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Shipping Details',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // AD SOYAD INPUT
              TextFormField(
                decoration: _buildInputDecoration(
                  theme,
                  'Full Name',
                  Icons.person,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty)
                    return 'Please enter your full name';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // ADRES INPUT
              TextFormField(
                maxLines: 3,
                decoration: _buildInputDecoration(
                  theme,
                  'Shipping Address',
                  Icons.location_on,
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 10)
                    return 'Please enter a valid address';
                  return null;
                },
              ),
              const SizedBox(height: 32),

              const Text(
                'Payment Details',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // KART NUMARASI INPUT
              TextFormField(
                keyboardType: TextInputType.number,
                decoration: _buildInputDecoration(
                  theme,
                  'Card Number',
                  Icons.credit_card,
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 16)
                    return 'Card number must be at least 16 digits';
                  return null;
                },
              ),
              const SizedBox(height: 40),

              // TOPLAM VE ÖDEME BUTONU
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: theme.colorScheme.primary.withOpacity(0.2),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total to Pay:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '\$${total.toInt()}',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.secondary,
                    foregroundColor: theme.colorScheme.surface,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed:
                      _processPayment, // Butona basınca doğrulama çalışır
                  child: const Text(
                    'Confirm Payment',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Tasarımı temiz tutmak için input dekorasyonunu ayıran yardımcı metod
  InputDecoration _buildInputDecoration(
    ThemeData theme,
    String hint,
    IconData icon,
  ) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: Colors.grey),
      filled: true,
      fillColor: theme.colorScheme.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }
}
