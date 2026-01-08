import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => BizFlowProvider(),
      child: const BizFlowApp(),
    ),
  );
}

class BizFlowApp extends StatelessWidget {
  const BizFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        textTheme: GoogleFonts.interTextTheme(),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2D62ED)),
        useMaterial3: true,
      ),
      home: const MainNavigation(),
    );
  }
}

// --- LOGIC QUẢN LÝ DỮ LIỆU (Dựa trên ERD của bạn) ---
class BizFlowProvider extends ChangeNotifier {
  // Danh sách đơn hàng từ thực thể ORDER
  final List<Map<String, dynamic>> _orders = [
    {'id': 'F1001', 'customer': 'Nguyễn Văn A', 'amount': 1500000.0, 'status': 'Completed'},
    {'id': 'F1002', 'customer': 'Trần Thị B', 'amount': 2450000.0, 'status': 'Pending'},
  ];

  List<Map<String, dynamic>> get orders => _orders;

  // Tính tổng doanh thu (để hiển thị trên Dashboard)
  double get totalRevenue => _orders
      .where((o) => o['status'] == 'Completed')
      .fold(0, (sum, item) => sum + item['amount']);

  // Tính tổng nợ (Thực thể DEBT trong ERD)
  double get totalDebt => 12500000.0; 

  void addOrderFromAI(String name, double price) {
    _orders.insert(0, {'id': 'AI${_orders.length}', 'customer': name, 'amount': price, 'status': 'Pending'});
    notifyListeners();
  }
}

// --- GIAO DIỆN CHÍNH ---
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _index = 0;
  final List<Widget> _tabs = [const HomeTab(), const OrderTab(), const Center(child: Text('Báo cáo')), const ProfileTab()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _tabs[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF2D62ED),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'TRANG CHỦ'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'ĐƠN HÀNG'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart_rounded), label: 'BÁO CÁO'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'CÁ NHÂN'),
        ],
      ),
      // Nút AI Assistant đặc trưng của đề tài BizFlow
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAIAssistant(context),
        backgroundColor: const Color(0xFF2D62ED),
        child: const Icon(Icons.mic, color: Colors.white),
      ),
    );
  }

  void _showAIAssistant(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: const Text('AI đang lắng nghe... "Lấy 5 bao xi măng cho ông Ba, ghi nợ"'),
      ),
    );
  }
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final data = Provider.of<BizFlowProvider>(context);
    return CustomScrollView(
      slivers: [
        _buildAppBar(),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildStatCards(data),
                const SizedBox(height: 20),
                _buildOrderList(data),
              ],
            ),
          ),
        )
      ],
    );
  }

  Widget _buildAppBar() {
    return const SliverAppBar(
      backgroundColor: Color(0xFF2D62ED),
      title: Text('BizFlow Dashboard', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      pinned: true,
    );
  }

  Widget _buildStatCards(BizFlowProvider data) {
    return Row(
      children: [
        _card('Doanh thu', '${data.totalRevenue / 1000000}M', Colors.blue),
        const SizedBox(width: 10),
        _card('Tổng nợ KH', '${data.totalDebt / 1000000}M', Colors.orange),
      ],
    );
  }

  Widget _card(String title, String val, Color col) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: col.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: col, fontWeight: FontWeight.bold)),
            Text(val, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: col)),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderList(BizFlowProvider data) {
    return Column(
      children: data.orders.map((o) => Card(
        child: ListTile(
          leading: const Icon(Icons.shopping_bag, color: Color(0xFF2D62ED)),
          title: Text(o['customer']),
          subtitle: Text('Mã: ${o['id']} - ${o['amount']}đ'),
          trailing: Text(o['status'], style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      )).toList(),
    );
  }
}

class OrderTab extends StatelessWidget { const OrderTab({super.key}); @override Widget build(BuildContext context) => const Center(child: Text('Danh sách đơn hàng chi tiết')); }
class ProfileTab extends StatelessWidget { const ProfileTab({super.key}); @override Widget build(BuildContext context) => const Center(child: Text('Cài đặt cửa hàng')); }