import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bài thực hành 2',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // Chỉ số trang hiện tại của BottomNavigationBar
  int _currentIndex = 0;

  // Danh sách các màn hình tương ứng với 3 mục ở BottomNavigationBar
  final List<Widget> _pages = const [
    FormTab(),       // Mục 0: Trang chủ (Form nhập liệu - Bước 3)
    TravelTab(),     // Mục 1: Tìm kiếm (TabBar du lịch - Bước 2)
    Center(          // Mục 2: Chụp ảnh
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.camera_alt, size: 80, color: Colors.blueGrey),
          SizedBox(height: 12),
          Text('Chức năng Chụp ảnh (Camera)', style: TextStyle(fontSize: 18)),
        ],
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // BƯỚC 1: Cấu trúc đa phân vùng Scaffold
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nguyễn Trần Vũ Khang'),
        backgroundColor: Colors.blue.shade100,
      ),
      // Menu vuốt từ cạnh trái (Drawer)
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: const Text('Nguyễn Trần Vũ Khang'),
              accountEmail: const Text('sinhvien@cntt.edu.vn'),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                backgroundImage: NetworkImage(
                  'https://avatars.githubusercontent.com/u/290560984?v=4&size=400',
                ),
              ),
              decoration: const BoxDecoration(color: Colors.blue),
            ),
            ListTile(
              leading: const Icon(Icons.inbox),
              title: const Text('Hộp thư'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.star),
              title: const Text('Chính'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('Mạng xã hội'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.local_offer),
              title: const Text('Khuyến mãi'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
      body: _pages[_currentIndex],
      // Thanh điều hướng đáy BottomNavigationBar (3 mục)
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Trang chủ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Tìm kiếm',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.camera_alt),
            label: 'Chụp ảnh',
          ),
        ],
      ),
    );
  }
}

// ==========================================
// BƯỚC 2: TabBar và TabBarView du lịch
// ==========================================
class TravelTab extends StatelessWidget {
  const TravelTab({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Container(
            color: Colors.blue.shade50,
            child: const TabBar(
              tabs: [
                Tab(icon: Icon(Icons.directions_car), text: 'Xe hơi'),
                Tab(icon: Icon(Icons.directions_transit), text: 'Tàu hỏa'),
                Tab(icon: Icon(Icons.directions_bike), text: 'Xe đạp'),
              ],
            ),
          ),
          const Expanded(
            child: TabBarView(
              children: [
                Center(child: Icon(Icons.directions_car, size: 120, color: Colors.blue)),
                Center(child: Icon(Icons.directions_transit, size: 120, color: Colors.green)),
                Center(child: Icon(Icons.directions_bike, size: 120, color: Colors.orange)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// BƯỚC 3: Form thu thập thông tin người dùng
// ==========================================
class FormTab extends StatefulWidget {
  const FormTab({super.key});

  @override
  State<FormTab> createState() => _FormTabState();
}

class _FormTabState extends State<FormTab> {
  final _formKey = GlobalKey<FormState>();

  final _lastNameController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _dobController = TextEditingController();

  String _gender = 'Nam';
  double _age = 20;

  @override
  void dispose() {
    _lastNameController.dispose();
    _firstNameController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  // Hàm mở hộp thoại chọn ngày sinh showDatePicker()
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2005),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _dobController.text = '${picked.day}/${picked.month}/${picked.year}';
      });
    }
  }

  // Hàm xác thực và hiển thị AlertDialog chúc mừng
  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final fullName = '${_lastNameController.text} ${_firstNameController.text}';
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Chúc mừng!'),
          content: Text(
            'Thông tin của bạn đã được ghi nhận:\n'
                '- Họ và tên: $fullName\n'
                '- Giới tính: $_gender\n'
                '- Tuổi: ${_age.round()}\n'
                '- Ngày sinh: ${_dobController.text}',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                // Xóa dữ liệu form sau khi hợp lệ
                _formKey.currentState!.reset();
                _lastNameController.clear();
                _firstNameController.clear();
                _dobController.clear();
                setState(() {
                  _gender = 'Nam';
                  _age = 20;
                });
              },
              child: const Text('Đóng & Xóa Form'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'THÔNG TIN NGƯỜI DÙNG',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Hàng ngang Row chứa 2 ô Họ và Tên (chia đều bằng Expanded)
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _lastNameController,
                    decoration: const InputDecoration(
                      labelText: 'Họ',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().length <= 3) {
                        return 'Nhập > 3 ký tự';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _firstNameController,
                    decoration: const InputDecoration(
                      labelText: 'Tên',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().length <= 3) {
                        return 'Nhập > 3 ký tự';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Nhóm Radio chọn Giới tính (Nam/Nữ)
            const Text('Giới tính:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Nam'),
                    value: 'Nam',
                    groupValue: _gender,
                    onChanged: (value) {
                      setState(() => _gender = value!);
                    },
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Nữ'),
                    value: 'Nữ',
                    groupValue: _gender,
                    onChanged: (value) {
                      setState(() => _gender = value!);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Slider chọn độ tuổi từ 0 đến 100
            Text(
              'Độ tuổi: ${_age.round()} tuổi',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            Slider(
              value: _age,
              min: 0,
              max: 100,
              divisions: 100,
              label: _age.round().toString(),
              onChanged: (value) {
                setState(() => _age = value);
              },
            ),
            const SizedBox(height: 12),

            // Ô Ngày sinh có biểu tượng lịch mở showDatePicker()
            TextFormField(
              controller: _dobController,
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'Ngày sinh',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () => _selectDate(context),
                ),
              ),
              onTap: () => _selectDate(context),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Vui lòng chọn ngày sinh';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Nút ElevatedButton gửi Form
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _submitForm,
                child: const Text('GỬI THÔNG TIN', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}