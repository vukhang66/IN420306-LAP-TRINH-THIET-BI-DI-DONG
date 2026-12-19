import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'container_dimension_controller.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ContainerDimensionController(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bài thực hành 3',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      // Bước 1: Định nghĩa bản đồ Named Routes
      initialRoute: '/',
      routes: {
        '/': (context) => const Page1(),
        '/second': (context) => const Page2(),
        '/third': (context) => const Page3(),
      },
    );
  }
}

// TRANG 1
class Page1 extends StatelessWidget {
  const Page1({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Page 1 - Khởi đầu'),
        backgroundColor: Colors.blue.shade100,
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            // Chuyển sang Page2 bằng pushNamed
            Navigator.pushNamed(context, '/second');
          },
          child: const Text('Đi tới Page 2 (pushNamed)'),
        ),
      ),
    );
  }
}
// TRANG 2
class Page2 extends StatefulWidget {
  const Page2({super.key});

  @override
  State<Page2> createState() => _Page2State();
}

class _Page2State extends State<Page2> {
  final TextEditingController _radiusController = TextEditingController();

  @override
  void dispose() {
    _radiusController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Page 2 - Provider & Kích thước'),
        backgroundColor: Colors.green.shade100,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Bước 2: Dùng Consumer lắng nghe thay đổi bán kính thời gian thực
            Consumer<ContainerDimensionController>(
              builder: (context, controller, child) {
                return Column(
                  children: [
                    Container(
                      width: controller.radius * 2,
                      height: controller.radius * 2,
                      decoration: BoxDecoration(
                        color: Colors.blueAccent,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${controller.radius.round()} px',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Bước 3: Ô TextField chỉ nhận số 0-9 và hiển thị lỗi đỏ nếu sai
                    TextField(
                      controller: _radiusController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: InputDecoration(
                        labelText: 'Nhập bán kính mới (10 - 200)',
                        border: const OutlineInputBorder(),
                        errorText: controller.errorMessage,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          controller.updateRadius(_radiusController.text.trim());
                        },
                        child: const Text('Cập nhật'),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                // Chuyển sang Page3 bằng MaterialPageRoute
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const Page3()),
                );
              },
              child: const Text('Đi tới Page 3 (MaterialPageRoute)'),
            ),
          ],
        ),
      ),
    );
  }
}
// TRANG 3
class Page3 extends StatelessWidget {
  const Page3({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Page 3 - Trang cuối'),
        backgroundColor: Colors.orange.shade100,
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            // Quay thẳng về Page1 ('/')
            Navigator.popUntil(context, ModalRoute.withName('/'));
          },
          child: const Text('Quay lại (Navigator.pop)'),
        ),
      ),
    );
  }
}