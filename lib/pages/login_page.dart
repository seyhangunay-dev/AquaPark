import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';


class LoginPage extends StatefulWidget {

  const LoginPage({super.key});

  @override
  State <LoginPage> createState() => _LoginPageState();
}
  class _LoginPageState extends State<LoginPage>
  {

    final idController = TextEditingController(text: '25861');
    final usernameController = TextEditingController(text:'seyhan');
    final passwordController = TextEditingController(text: 'Seyhan123.');

    String mesaj = '';


    Future<void> login() async {
      try {
        final url = Uri.parse('https://4001.hoteladvisor.net');

        final response = await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'Action': 'Login',
            'Usercode': usernameController.text,
            'Password': passwordController.text,
            'Tenant': idController.text
          }),
        );

        final decodedBody = json.decode(utf8.decode(response.bodyBytes));

        if (response.statusCode != 200) {
          throw decodedBody["Message"] ?? "HTTP ${response.statusCode}";
        }
        if (decodedBody['Success'] == true) {
          setState(() {
            mesaj = 'Giriş başarılı';
          });
        } else {
          setState(() {
            mesaj = 'Kullanıcı adı veya şifre hatalı';
          });
        }
      } catch (e) {
        print('İstek hatası: $e');
      }
    }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Stack(
      children: [
        SizedBox.expand(
          child: Image.asset('assets/images/loginbackground.jpg', fit: BoxFit.cover),
        ),
        Center(
          child: Container(
            margin: EdgeInsets.all(24),
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.55),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 20,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Giriş Yap',
                  style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 24),
                TextField(
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  controller: idController,
                  decoration: InputDecoration(
                    labelText: 'Kurum Id',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                SizedBox(height: 16),
                TextField(

                  controller: usernameController,
                  decoration: InputDecoration(
                    labelText: 'Kullanıcı Adı',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Şifre',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    print('Giriş Yap butonuna basıldı');
                    login();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyan,
                    foregroundColor: Colors.white,
                    minimumSize: Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)
                    )
                  ),
                  child: Text('Giriş Yap',
                    style:TextStyle(fontSize:18,fontWeight: FontWeight.bold),),

                ),
                SizedBox(height: 16),
                Text(
                  mesaj,
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ],
    ),


    );
  }
  }



