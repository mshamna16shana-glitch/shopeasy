import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

String getText(Map<String, dynamic> data, List<String> keys) {
  for (final k in keys) {
    if (data[k] != null && data[k].toString().isNotEmpty) {
      return data[k].toString();
    }
  }
  return '';
}

num getPrice(Map<String, dynamic> data) {
  final v = data['price'] ?? 0;
  if (v is num) return v;
  return num.tryParse(v.toString()) ?? 0;
}

String productImage(String name, String image) {
  final n = name.toLowerCase();
  if (n.contains('headphone')) {
    return 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=500';
  }
  if (n.contains('t-shirt') || n.contains('shirt')) {
    return 'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=500';
  }
  if (n.contains('phone')) {
    return 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=500';
  }
  if (n.contains('watch')) {
    return 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=500';
  }
  if (n.contains('shoe')) {
    return 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=500';
  }
  if (n.contains('laptop')) {
    return 'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=500';
  }
  if (n.contains('sofa')) {
    return 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=500';
  }
  if (n.contains('bag')) {
    return 'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=500';
  }
  if (image.startsWith('http')) return image;
  return 'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=500';
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ShopEasy',
      theme: ThemeData(colorSchemeSeed: Colors.deepPurple, useMaterial3: true),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.hasData) return const HomeScreen();
          return const LoginScreen();
        },
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool isLogin = true;
  bool loading = false;

  Future<void> submit() async {
    setState(() => loading = true);
    try {
      if (isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailCtrl.text.trim(), password: passCtrl.text.trim());
      } else {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: emailCtrl.text.trim(), password: passCtrl.text.trim());
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? 'Something went wrong')));
      }
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ShopEasy')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.shopping_bag, size: 80, color: Colors.deepPurple),
                const SizedBox(height: 16),
                Text(isLogin ? 'Welcome Back' : 'Create Account',
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                TextField(controller: emailCtrl, keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
                const SizedBox(height: 16),
                TextField(controller: passCtrl, obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder())),
                const SizedBox(height: 24),
                SizedBox(width: double.infinity, height: 50,
                    child: ElevatedButton(onPressed: loading ? null : submit,
                        child: loading ? const CircularProgressIndicator()
                            : Text(isLogin ? 'Login' : 'Register'))),
                TextButton(onPressed: () => setState(() => isLogin = !isLogin),
                    child: Text(isLogin ? 'New user? Create account' : 'Already have account? Login')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final List<Map<String, dynamic>> cart = [];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String search = '';
  String category = 'All';
  final categories = ['All', 'Electronics', 'Fashion', 'Home'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ShopEasy'),
        actions: [
          IconButton(
            icon: Badge(label: Text('${cart.length}'), isLabelVisible: cart.isNotEmpty,
                child: const Icon(Icons.shopping_cart)),
            onPressed: () async {
              await Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const CartScreen()));
              setState(() {});
            },
          ),
          IconButton(icon: const Icon(Icons.logout),
              onPressed: () => FirebaseAuth.instance.signOut()),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (v) => setState(() => search = v.toLowerCase()),
              decoration: const InputDecoration(
                hintText: 'Search products...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          SizedBox(
            height: 45,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: categories.map((c) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(label: Text(c), selected: category == c,
                    onSelected: (_) => setState(() => category = c)),
              )).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('products').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No products found'));
                }
                final products = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final name = getText(data, ['name', 'title']).toLowerCase();
                  final cat = getText(data, ['category']);
                  return name.contains(search) &&
                      (category == 'All' || cat == category);
                }).toList();

                if (products.isEmpty) {
                  return const Center(child: Text('No matching products'));
                }

                return LayoutBuilder(
                  builder: (context, constraints) {
                    int count = 2;
                    if (constraints.maxWidth > 1000) count = 5;
                    else if (constraints.maxWidth > 700) count = 4;
                    else if (constraints.maxWidth > 500) count = 3;

                    return GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: count,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.75,
                      ),
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final data = products[index].data() as Map<String, dynamic>;
                        final name = getText(data, ['name', 'title']);
                        final price = getPrice(data);
                        final image = productImage(
                            name, getText(data, ['image', 'imageUrl', 'img', 'photo']));
                        final cat = getText(data, ['category']);

                        return Card(
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Container(
                                  width: double.infinity,
                                  color: Colors.deepPurple.shade50,
                                  child: Image.network(image, fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const Center(
                                          child: Icon(Icons.shopping_bag,
                                              size: 50, color: Colors.deepPurple))),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(name, maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontWeight: FontWeight.bold)),
                                    Text(cat, style: const TextStyle(color: Colors.grey)),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text('₹$price',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: Colors.deepPurple)),
                                        IconButton(
                                          icon: const Icon(Icons.add_shopping_cart),
                                          onPressed: () {
                                            setState(() => cart.add(data));
                                            ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(content: Text('$name added to cart')));
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool placing = false;
  num get total => cart.fold(0, (sum, item) => sum + getPrice(item));

  Future<void> placeOrder() async {
    setState(() => placing = true);
    final user = FirebaseAuth.instance.currentUser;
    await FirebaseFirestore.instance.collection('orders').add({
      'email': user?.email,
      'items': cart.map((e) => getText(e, ['name', 'title'])).toList(),
      'total': total,
      'status': 'Placed',
      'createdAt': FieldValue.serverTimestamp(),
    });
    setState(() { cart.clear(); placing = false; });
    if (mounted) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          icon: const Icon(Icons.notifications_active, color: Colors.green, size: 50),
          title: const Text('Order Successful! 🎉'),
          content: const Text('Your order has been placed successfully.'),
          actions: [
            TextButton(
              onPressed: () { Navigator.pop(context); Navigator.pop(context); },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Cart')),
      body: cart.isEmpty
          ? const Center(child: Text('Cart is empty'))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cart.length,
                    itemBuilder: (context, index) {
                      final item = cart[index];
                      return ListTile(
                        leading: const Icon(Icons.shopping_bag),
                        title: Text(getText(item, ['name', 'title'])),
                        subtitle: Text('₹${getPrice(item)}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => setState(() => cart.removeAt(index)),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          Text('₹$total', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity, height: 50,
                        child: ElevatedButton(
                          onPressed: placing ? null : placeOrder,
                          child: placing ? const CircularProgressIndicator()
                              : const Text('Place Order'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}