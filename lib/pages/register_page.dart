import 'package:Maaliyad/components/bottom_nav_bar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final auth = FirebaseAuth.instance;

  // Register Function
  void registerUser() async {
    // check password macth
    if (passwordController.text != confirmPasswordController.text) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Password are not Macth")));
      return;
    }

    try {
      // ==========================================================
      // CREATE ACCOUNT FIREBASE
      // ==========================================================
      // Halkan waxaan Firebase Authentication ku sameyneynaa
      // account cusub oo leh Email iyo Password.
      //
      // Firebase Auth wuxuu halkan kaydinayaa:
      // - Email
      // - Password
      // - UID
      //
      // Laakiin Name si otomaatig ah uma kaydinayo.
      // Sidaas darteed waxaan hoos ku dari doonaa Name-ka.
      // ==========================================================

      UserCredential credential = await auth.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      // ==========================================================
      // SAVE USER NAME IN FIREBASE AUTHENTICATION
      // ==========================================================
      // nameController wuxuu hayaa magaca user-ka uu qoray.
      //
      // updateDisplayName() wuxuu magaca ku kaydinayaa
      // Firebase Authentication gudaha "Display Name".
      //
      // Tusaale:
      // Name: Ahmed Ali
      // Email: ahmed@gmail.com
      //
      // Firebase Auth:
      // displayName -> Ahmed Ali
      // email       -> ahmed@gmail.com
      // ==========================================================

      await credential.user!.updateDisplayName(nameController.text.trim());

      // ==========================================================
      // REFRESH USER DATA
      // ==========================================================
      // reload() wuxuu Firebase ka soo cusbooneysiinayaa
      // xogta user-ka si displayName-ka cusub loo helo.
      // ==========================================================

      await credential.user!.reload();

      // ==========================================================
      // HADII LAGU GUULEYSTO
      // ==========================================================
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => BottomNavBar()),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Create An Accunt",
                style: TextStyle(
                  fontSize: 35,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              SizedBox(height: 20),

              Text(
                "To create an Account Enter Your Email And Password",
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),

              SizedBox(height: 40),

              Container(
                padding: EdgeInsets.symmetric(horizontal: 20),
                width: double.infinity,
                height: 55,
                decoration: BoxDecoration(
                  color: Color(0xff1F1F1F),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: TextField(
                  controller: nameController,
                  cursorColor: Colors.white,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  decoration: InputDecoration(
                    icon: Icon(Icons.person_outlined, color: Colors.grey),
                    hintText: "Enter Your Name",
                    hintStyle: const TextStyle(color: Colors.grey),
                    border: InputBorder.none,
                  ),
                ),
              ),

              SizedBox(height: 20),

              Container(
                padding: EdgeInsets.symmetric(horizontal: 20),
                width: double.infinity,
                height: 55,
                decoration: BoxDecoration(
                  color: Color(0xff1F1F1F),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: TextField(
                  controller: emailController,
                  cursorColor: Colors.white,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  decoration: InputDecoration(
                    icon: Icon(Icons.email_outlined, color: Colors.grey),
                    hintText: "Enter Your Email",
                    hintStyle: const TextStyle(color: Colors.grey),
                    border: InputBorder.none,
                  ),
                ),
              ),

              SizedBox(height: 20),

              Container(
                padding: EdgeInsets.symmetric(horizontal: 20),
                width: double.infinity,
                height: 55,
                decoration: BoxDecoration(
                  color: Color(0xff1F1F1F),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: TextField(
                  controller: passwordController,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  cursorColor: Colors.white,
                  obscureText: true,
                  decoration: InputDecoration(
                    icon: Icon(Icons.lock_outlined, color: Colors.white),
                    hintText: "Enter Your Password",
                    hintStyle: const TextStyle(color: Colors.grey),
                    border: InputBorder.none,
                  ),
                ),
              ),

              SizedBox(height: 20),

              Container(
                padding: EdgeInsets.symmetric(horizontal: 20),
                width: double.infinity,
                height: 55,
                decoration: BoxDecoration(
                  color: Color(0xff1F1F1F),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: TextField(
                  controller: confirmPasswordController,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  cursorColor: Colors.white,
                  obscureText: true,
                  decoration: InputDecoration(
                    icon: Icon(Icons.lock_outlined, color: Colors.grey),
                    hintText: "Enter Your Password",
                    hintStyle: const TextStyle(color: Colors.grey),
                    border: InputBorder.none,
                  ),
                ),
              ),

              SizedBox(height: 40),

              InkWell(
                onTap: registerUser,
                child: Container(
                  width: double.infinity,
                  height: 55,
                  decoration: BoxDecoration(
                    color: Color(0xff7FFC01),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Center(
                    child: Text(
                      "Register",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Alredy Have have an Account?",
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),

                  SizedBox(width: 10),

                  InkWell(
                    onTap: () => {Navigator.pop(context)},
                    child: Text(
                      "Login",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Color(0xff7FFC01),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
