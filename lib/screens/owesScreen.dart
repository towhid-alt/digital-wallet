import 'dart:convert';

import 'package:digital_wallet/bloc/auth/auth_bloc.dart';
import 'package:digital_wallet/bloc/owes/owes_bloc.dart';
import 'package:digital_wallet/bloc/payment/payment_bloc.dart';
import 'package:digital_wallet/confiq/appConfigue.dart';
import 'package:digital_wallet/services/upi_service.dart';
import 'package:digital_wallet/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class OwesScreen extends StatefulWidget {
  final String currentUserId;
  const OwesScreen({super.key, required this.currentUserId});

  @override
  State<OwesScreen> createState() => _OwesScreenState();
}

class _OwesScreenState extends State<OwesScreen> with WidgetsBindingObserver {
  Map<String, String>? _selectedOweDetails;
  bool showPaymentConfirmation = false;
  bool isPaymentLaunched = false;
  int? _currentPaymentOweId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _fetchOwes();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        isPaymentLaunched &&
        _currentPaymentOweId != null) {
      setState(() {
        showPaymentConfirmation = true;
        isPaymentLaunched = false;
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _fetchOwes() {
    context.read<OwesBloc>().add(
      FetchOwesEvent(currentUserId: widget.currentUserId),
    );
  }

  void _updateOweStatus(int oweId, String oweStatus, String paymentStatus) {
    context.read<PaymentBloc>().add(
      UpdateOweStatus(
        oweId: oweId,
        oweStatus: oweStatus,
        paymentStatus: paymentStatus,
      ),
    );
  }

  Future<Map<String, dynamic>> _createPayment(int oweId) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/api/payments/create'),
        headers: {
          'Content-Type': 'application/json',
          if (AuthService.accessToken != null)
            'Authorization': 'Bearer ${AuthService.accessToken}',
        },
        body: jsonEncode({'oweId': oweId}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data is Map<String, dynamic> ? data : {};
      } else {
        throw Exception('Failed to create payment');
      }
    } catch (e) {
      print('Error creating payment: $e');
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentPaymentOweId = _currentPaymentOweId;

    return BlocListener<PaymentBloc, PaymentState>(
      listener: (context, state) {
        if (state is PaymentUpdated) {
          _fetchOwes();
        } else if (state is PaymentUpdateError) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not update payment status')),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        margin: const EdgeInsets.all(8),
                        constraints: const BoxConstraints(
                          maxWidth: 700,
                          minHeight: 300,
                        ),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 40, 43, 40),
                          shape: BoxShape.rectangle,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 16, top: 16),
                              child: Text(
                                'Available Owe Coins:',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Padding(
                              padding: const EdgeInsets.only(left: 16),
                              child: Text(
                                '0',
                                style: TextStyle(
                                  fontSize: 45,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 30),

                            Center(
                              child: Wrap(
                                spacing: 100,
                                runSpacing: 30,
                                children: [
                                  Column(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Text(
                                          'Total owes:',
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      // const SizedBox(height: 5),
                                      Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: BlocBuilder<OwesBloc, OwesState>(
                                          builder: (context, state) {
                                            if (state is OwesLoaded) {
                                              return Text(
                                                '- ₹${NumberFormat('#,##,###').format(state.totalAmount)}',
                                                style: TextStyle(
                                                  fontSize: 55,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.red,
                                                ),
                                              );
                                            }
                                            return const Text(
                                              '+₹0',
                                              style: TextStyle(
                                                fontSize: 22,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Text(
                                          'Amount owed to you:',
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      //const SizedBox(height: 2),
                                      Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: BlocBuilder<OwesBloc, OwesState>(
                                          builder: (context, state) {
                                            if (state is OwesLoaded) {
                                              return Text(
                                                '+ ₹${NumberFormat('#,##,###').format(state.plusAmount)}',
                                                style: TextStyle(
                                                  fontSize: 55,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.green,
                                                ),
                                              );
                                            }
                                            return const Text(
                                              '+₹0',
                                              style: TextStyle(
                                                fontSize: 22,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Unpaid Owes',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 25,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: BlocBuilder<OwesBloc, OwesState>(
                        builder: (context, state) {
                          if (state is OwesLoading) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          if (state is OwesError) {
                            return Center(
                              child: Text(
                                'Error fetching owes',
                                style: const TextStyle(color: Colors.white),
                              ),
                            );
                          }
                          if (state is OwesLoaded) {
                            final owes = state.owes
                                .where(
                                  (owe) =>
                                      owe is Map &&
                                      owe['receiverId']?.toString() ==
                                          widget.currentUserId && owe['status'] == 'ACCEPTED',
                                )
                                .toList();
                            if (owes.isEmpty) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 16),
                                  child: Text(
                                    'No owes yet',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              );
                            }

                            return ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: owes.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final owe = owes[index];
                                final oweMap = owe is Map
                                    ? owe
                                    : <dynamic, dynamic>{};
                                final amount =
                                    oweMap['amount']?.toString() ?? '0';
                                final createdAt =
                                    oweMap['createdAt']?.toString() ??
                                    'Unknown';
                                final sender = oweMap['sender'];
                                final senderName = sender is Map
                                    ? sender['username']?.toString() ??
                                          'Unknown'
                                    : 'Unknown';
                                final oweDetail = owe['detail'];
                                final oweId = owe['id'];

                                final senderWidget = Text(
                                  senderName,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white),
                                );
                                final amountWidget = RichText(
                                  text: TextSpan(
                                    style: const TextStyle(color: Colors.white),
                                    children: [
                                      const TextSpan(text: '₹'),
                                      TextSpan(text: amount),
                                    ],
                                  ),
                                );
                                final payButton = ElevatedButton(
                                  onPressed: () async {
                                    Map<String, dynamic> payment =
                                        await _createPayment(oweId);
                                    if (!mounted) return;
                                    setState(() {
                                      isPaymentLaunched = true;
                                      _currentPaymentOweId = oweId;
                                    });

                                    final launched = await UpiService.pay(
                                      upiId: payment['receiverUpiId'],
                                      receiverName: payment['receiverName'],
                                      amount: double.parse(payment['amount']),
                                      transactionId: payment['transactionId'],
                                    );

                                    if (!launched &&//TODO: Update the payment status to 'CANCELLED', if UPI app doesn't launch
                                        mounted &&
                                        context.mounted) {
                                      setState(() {
                                        isPaymentLaunched = false;
                                        _currentPaymentOweId = null;
                                      });
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Could not open UPI app',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                  ),
                                  child: const Text(
                                    'Pay now',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                );
                                final detailsButton = ElevatedButton(
                                  onPressed: () {
                                    setState(() {
                                      _selectedOweDetails = {
                                        'senderName': senderName,
                                        'amount': amount,
                                        'createdAt': createdAt,
                                        'detail': oweDetail,
                                      };
                                    });
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                  ),
                                  child: const Text(
                                    'Details',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                );

                                return LayoutBuilder(
                                  builder: (context, constraints) {
                                    if (constraints.maxWidth < 500) {
                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(child: senderWidget),
                                              const SizedBox(width: 16),
                                              amountWidget,
                                            ],
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.end,
                                            children: [
                                              payButton,
                                              const SizedBox(width: 10),
                                              detailsButton,
                                            ],
                                          ),
                                        ],
                                      );
                                    }

                                    return Row(
                                      children: [
                                        Expanded(child: senderWidget),
                                        const SizedBox(width: 16),
                                        amountWidget,
                                        const SizedBox(width: 16),
                                        payButton,
                                        const SizedBox(width: 10),
                                        detailsButton,
                                      ],
                                    );
                                  },
                                );
                              },
                            );
                          }
                          return const Center(
                            child: Text(
                              'Initializing owes',
                              style: TextStyle(color: Colors.white),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_selectedOweDetails != null)
              Stack(
                children: [
                  ModalBarrier(
                    color: Colors.black54,
                    dismissible: true,
                    onDismiss: () => setState(() => _selectedOweDetails = null),
                  ),
                  Center(
                    child: Dialog(
                      backgroundColor: const Color.fromARGB(255, 40, 43, 40),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Owe details',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => setState(
                                    () => _selectedOweDetails = null,
                                  ),
                                  icon: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Sender: ${_selectedOweDetails!['senderName']}',
                              style: const TextStyle(color: Colors.white),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Amount: ₹${_selectedOweDetails!['amount']}',
                              style: const TextStyle(color: Colors.white),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Detail: ${_selectedOweDetails!['detail']}',
                              style: const TextStyle(color: Colors.white),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Created: ${_formatCreatedAt(_selectedOweDetails!['createdAt']!)}',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            if (showPaymentConfirmation && currentPaymentOweId != null)
              Stack(
                children: [
                  ModalBarrier(
                    color: Colors.black54,
                    dismissible: true,
                    onDismiss: () => setState(() {
                      showPaymentConfirmation = false;
                      _currentPaymentOweId = null;
                    }),
                  ),
                  Center(
                    child: Dialog(
                      backgroundColor: const Color.fromARGB(255, 40, 43, 40),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.info_outline,
                              color: Colors.blue,
                              size: 60,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Confirm payment status',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Was the payment successful?',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  showPaymentConfirmation = false;
                                  _currentPaymentOweId = null;
                                });
                                _updateOweStatus(
                                  currentPaymentOweId,
                                  'PAID',
                                  'SUCCESSFUL',
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                              ),
                              child: const Text(
                                'Yes, payment successful',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                            const SizedBox(height: 8),
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  showPaymentConfirmation = false;
                                  _currentPaymentOweId = null;
                                });
                                _updateOweStatus(
                                  currentPaymentOweId,
                                  'ACCEPTED',
                                  'UNSUCCESSFUL', 
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                              ),
                              child: const Text(
                                'No, payment failed',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  String _formatCreatedAt(String createdAt) {
    final dateTime = DateTime.tryParse(createdAt);
    return dateTime?.toLocal().toString() ?? createdAt;
  }
}
