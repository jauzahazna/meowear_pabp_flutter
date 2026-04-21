import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../services/api_service.dart';

class OrderHistoryScreen extends StatefulWidget {
  @override
  _OrderHistoryScreenState createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  bool _isLoading = true;
  List<dynamic> _orders = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    try {
      final response = await ApiService.get('/order/current/user');
      setState(() {
        _orders = response['data'];
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('PESANAN SAYA', style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.w300)),
        centerTitle: true,
      ),
      body: _isLoading
          ? Center(child: SpinKitFadingCircle(color: Colors.black, size: 40))
          : _error != null
              ? Center(child: Text(_error!))
              : _orders.isEmpty
                  ? Center(child: Text('Belum ada pesanan'))
                  : ListView.builder(
                      padding: EdgeInsets.all(16),
                      itemCount: _orders.length,
                      itemBuilder: (context, index) {
                        final order = _orders[index];
                        return Container(
                          margin: EdgeInsets.only(bottom: 24),
                          decoration: BoxDecoration(
                            border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('INV-${order['_id'].toString().substring(order['_id'].toString().length - 6).toUpperCase()}',
                                          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
                                      SizedBox(height: 4),
                                      Text(order['createdAt'].toString().length >= 10 
                                          ? order['createdAt'].toString().substring(0, 10) 
                                          : order['createdAt'].toString(), 
                                          style: TextStyle(fontSize: 12, color: Colors.grey)),
                                    ],
                                  ),
                                  _buildStatusBadge(order['status']),
                                ],
                              ),
                              SizedBox(height: 16),
                              ... (order['itemsDetail'] as List).map((item) => Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(item['name'], 
                                          style: TextStyle(fontWeight: FontWeight.w400, color: Colors.grey[800])),
                                    ),
                                    Text('${item['quantity']} x', 
                                        style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                                  ],
                                ),
                              )).toList(),
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('TOTAL', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
                                    Text('Rp ${order['total']}', 
                                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'success':
        color = Colors.green;
        break;
      case 'pending':
        color = Colors.orange;
        break;
      case 'failed':
        color = Colors.red;
        break;
      default:
        color = Colors.grey;
    }
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        border: Border.all(color: color.withOpacity(0.2)),
        borderRadius: BorderRadius.zero,
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
      ),
    );
  }
}
