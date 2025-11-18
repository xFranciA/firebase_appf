import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  String errorMessage = '';

  Future<void> signIn() async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
    } catch (e) {
      setState(() {
        errorMessage = 'Error: ${e.toString()}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final inputWidth = MediaQuery.of(context).size.width * 0.85;
    const Color purpleMain = Color.fromARGB(255, 131, 67, 220);
    const Color purpleLight = Color.fromARGB(255, 180, 140, 255);

    return Scaffold(
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            children: [
              const SizedBox(height: 40),

              const CircleAvatar(
                radius: 50,
                backgroundImage: NetworkImage(
                  'https://img.freepik.com/vector-gratis/cute-cool-boy-dabbing-pose-dibujos-animados-vector-icono-ilustracion-concepto-icono-moda-personas-aislado_138676-5680.jpg?semt=ais_hybrid&w=740&q=80',
                ),
              ),

              const SizedBox(height: 20),
              const Text(
                'Bienvenido',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: purpleMain,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Iniciar sesión para continuar',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 30),

              SizedBox(
                width: inputWidth,
                child: TextField(
                  controller: emailController,
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico',
                    prefixIcon: Icon(Icons.email, color: Colors.black),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: inputWidth,
                child: TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Contraseña',
                    prefixIcon: Icon(Icons.lock, color: Colors.black),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 30),

              SizedBox(
                width: inputWidth,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purpleLight,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: signIn,
                  child: const Text('Iniciar sesión'),
                ),
              ),
              const SizedBox(height: 20),

              const Text('O iniciar sesión con:', style: TextStyle(fontSize: 14)),
              const SizedBox(height: 10),

              SizedBox(
                width: inputWidth,
                height: 48,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: purpleMain,
                    side: const BorderSide(color: purpleMain),
                  ),
                  onPressed: () {},
                  label: const Text('Google'),
                ),
              ),

              if (errorMessage.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Text(errorMessage, style: const TextStyle(color: Colors.red)),
                ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}