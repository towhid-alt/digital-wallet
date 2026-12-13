import 'package:digital_wallet/bloc/auth/auth_bloc.dart';
import 'package:digital_wallet/bloc/owes/owes_bloc.dart';
import 'package:digital_wallet/bloc/payment/payment_bloc.dart';
import 'package:digital_wallet/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.currentUser});
  final String currentUser;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  num plusAmount = 0;
  num totalOwes = 0;
  @override
  void initState() {
    super.initState();
    _fetchPayments();
    _fetchOwes();
  }

  void _fetchOwes(){
    context.read<OwesBloc>().add(
      FetchOwesEvent(currentUserId: widget.currentUser),
    );
  }

  void _logout() {
    context.read<AuthBloc>().add(LogoutRequested());
  }

  void _fetchPayments() {
    context.read<PaymentBloc>().add(FetchPayments());
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthUnauthenticated) {
              Navigator.of(
                context,
              ).pushNamedAndRemoveUntil('/login', (route) => false);
            } else if (state is AuthError) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
        ),
        BlocListener<PaymentBloc, PaymentState>(
          listener: (context, state) {
            if (state is PaymentUpdated) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Payment updated')));
            } else if (state is PaymentUpdateError) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Could not update payment')),
              );
            }
          },
        ),
        BlocListener<OwesBloc, OwesState>(
          listener: (context, state) {
            if (state is OwesLoaded) {
              plusAmount = state.plusAmount;
              totalOwes = state.totalAmount;
            }
          })
      ],
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is AuthUnauthenticated) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (state is AuthError) {
            return _buildHome('');
          }
          if (state is! AuthAuthenticated) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return _buildHome(state.username);
        },
      ),
    );
  }

  Widget _buildHome(String username) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 22, 22, 23),
      body: Column(
        children: [
          const SizedBox(height: 10,),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              shape: BoxShape.rectangle,
            ),
            child: Row(
              children: [
                Text(
                  'Owes',
                  style: TextStyle(
                    fontFamily: 'Varsity',
                    fontSize: 24,
                    color: Colors.green[400],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: RichText(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    text: TextSpan(
                      style: const TextStyle(color: Colors.white),
                      children: [
                        const TextSpan(text: 'Logged in as: '),
                        TextSpan(
                          text: username,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _logout,
                  icon: const Icon(
                    Icons.exit_to_app_outlined,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ),
          /**
           * After Nav bar
           */
          SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(height: 20),
                Container(
                  margin: EdgeInsets.all(8),
                  height: 200,
                  width: 700,
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 40, 43, 40),
                    shape: BoxShape.rectangle,
                    borderRadius: BorderRadius.circular(10),
                    //border: BoxBorder.all(color: Colors.black, width: 2)
                    image: DecorationImage(image: AssetImage('assets/images/owes-card.png'), fit: BoxFit.fill)
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildAmountSection()
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, '/chatHome');
                        },
                        child: Column(
                          children: [
                            Container(
                              width: 70,
                              height: 70,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.green,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2.0,
                                ),
                                image: DecorationImage(
                                  scale: 1.0,
                                  image: AssetImage('assets/icons/send_money.png'),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Owes Chat',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, '/friendRequest');
                        },
                        child: Column(
                          children: [
                            Container(
                              width: 70,
                              height: 70,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                                border: Border.all(
                                  color: Colors.black,
                                  width: 2.0,
                                ),
                                image: DecorationImage(
                                  scale: 1.0,
                                  image: AssetImage('assets/icons/owe_request.png'),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Friend Requests',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, '/owes', arguments: {
                            'currentUserId': widget.currentUser
                          });
                        },
                        child: Column(
                          children: [
                            Container(
                              width: 70,
                              height: 70,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                                border: Border.all(
                                  color: Colors.black,
                                  width: 2.0,
                                ),
                                image: DecorationImage(
                                  scale: 1.0,
                                  image: AssetImage('assets/icons/your_owes.png'),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Your Owes',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30,),
                const Text('Payments', style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 25
                ),),
                /**
                 * Payment Confirmation
                 */
                _buildPaymentSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentSection() {
    return BlocBuilder<PaymentBloc, PaymentState>(
      builder: (context, state) {
        if (state is PaymentsLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is PaymentsError) {
          return Center(
            child: const Text(
              'Error fetching payments',
              style: TextStyle(color: Colors.white),
            ),
          );
        }

        if (state is PaymentsFetched) {
          if (state.payments.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'No recent payments',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ),
            );
          }
          return Container(
            width: double.infinity,
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.only(top: 0),
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 40, 43, 40),
              borderRadius: BorderRadius.circular(10),
            ),
            child: ListView.separated(
              itemBuilder: ((context, index) {
                final payment = state.payments[index];
                final senderName = payment['sender']['username'].toString();
                final amount = payment['amount'].toString();

                return _buildPaymentCard(
                  senderName: senderName,
                  amount: amount,
                );
              }),
              separatorBuilder: (context, index) =>
                  const Divider(color: Colors.white, thickness: 1, height: 1),
              itemCount: state.payments.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
            ),
          );
        }
        return Center(child: Text('Initializing...'));
      },
    );
  }

  /**
   * Payments Card
   */
  Widget _buildPaymentCard({
    required String senderName,
    required String amount,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(text: TextSpan(
            style: TextStyle(fontSize: 17),
          children: [
            TextSpan(text: '$senderName ',style: TextStyle(
              fontWeight: FontWeight.bold
            )),
            TextSpan(text: 'has paid you '),
            TextSpan(text: '+ ₹$amount',style: TextStyle(
              fontWeight: FontWeight.bold,
              color: const Color.fromARGB(255, 136, 245, 140)
            ))
          ]))
        ],
      ),
    );
  }

  Widget _buildAmountSection(){
    return BlocBuilder<OwesBloc, OwesState>(builder: (context, state) {
      if (state is OwesLoaded) {
       return Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 16, top: 16),
                        child: Text(
                          'Total Owes:',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6,),
                      Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: Text('- ₹${NumberFormat('#,##,###').format(state.totalAmount)}',style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 35,
                        ),),
                      ),
                      //const SizedBox(height: 5,),
                      Padding(
                        padding: const EdgeInsets.only(left: 16, top: 4),
                        child: Text(
                          'Amount Owed to you:',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6,),
                      Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: Text('- ₹${NumberFormat('#,##,###').format(state.plusAmount)}',style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 35,
                        ),),
                      ),
                    ],
                  ); 
      }
      return Center(child: Text('Initializing...'));
    });
  }
}
