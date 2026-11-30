import 'package:digital_wallet/bloc/owes/owes_bloc.dart';
import 'package:digital_wallet/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OwesScreen extends StatefulWidget {
  final String currentUserId;

  const OwesScreen({super.key, required this.currentUserId});

  @override
  State<OwesScreen> createState() => _OwesScreenState();
}

class _OwesScreenState extends State<OwesScreen> {
  Map<String, String>? _selectedOweDetails;

  @override
  void initState() {
    super.initState();
    _fetchOwes();
  }

  void _fetchOwes() {
    context.read<OwesBloc>().add(
      FetchOwesEvent(currentUserId: widget.currentUserId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                      constraints: const BoxConstraints(maxWidth: 700),
                      height: 300,
                      width: 700,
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
                              'Available balance:',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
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
                          if (state.owes.isEmpty) {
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
                            itemCount: state.owes.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final owe = state.owes[index];
                              final oweMap = owe is Map
                                  ? owe
                                  : <dynamic, dynamic>{};
                              final amount =
                                  oweMap['amount']?.toString() ?? '0';
                              final createdAt =
                                  oweMap['createdAt']?.toString() ?? 'Unknown';
                              final sender = oweMap['sender'];
                              final senderName = sender is Map
                                  ? sender['username']?.toString() ?? 'Unknown'
                                  : 'Unknown';
                              final oweDetail = owe['detail'];

                              return Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      senderName,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  RichText(
                                    text: TextSpan(
                                      style: TextStyle(color: Colors.white),
                                      children: [
                                        TextSpan(text: '₹'),
                                        TextSpan(text: amount),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  ElevatedButton(
                                    onPressed: () {},
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                    ),
                                    child: const Text(
                                      'Pay now',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  ElevatedButton(
                                    onPressed: () {
                                      setState(() {
                                        _selectedOweDetails = {
                                          'senderName': senderName,
                                          'amount': amount,
                                          'createdAt': createdAt,
                                          'detail': oweDetail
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
                                  ),
                                ],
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
        ],
      ),
    );
  }

  String _formatCreatedAt(String createdAt) {
    final dateTime = DateTime.tryParse(createdAt);
    return dateTime?.toLocal().toString() ?? createdAt;
  }
}
