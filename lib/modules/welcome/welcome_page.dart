import 'package:aquapark/pages/login_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class WelcomePage extends StatelessWidget{


  Widget build(BuildContext context) {

    return  Scaffold( body: Stack(children: [
    SizedBox.expand(child: Image.asset('assets/images/aquabackground.jpg', fit: BoxFit.cover)),
      Positioned.fill(
        child: Container(
          color: Colors.black.withOpacity(0.3),
        ),
      ),
      Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('AquaPark', style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold, fontFamily: 'BitcountGridDouble')),
            SizedBox(height: 12),
            Text('Yaz boyu eğlence, serinlik ve adrenalin', style: TextStyle(color: Colors.white, fontSize: 16)),
            SizedBox(height: 12),
            Text('Onlarca kaydırak, dalga havuzu ve çocuk alanları', style: TextStyle(color: Colors.white, fontSize: 16)),
            SizedBox(height: 8),
            Text('Biletini telefondan al, sıra bekleme', style: TextStyle(color: Colors.white54, fontSize:14)),
          ],
        )
            ),
      Align(
        alignment: Alignment.bottomCenter,
        child:Padding(
      padding: EdgeInsetsGeometry.only(bottom:70),


        child:TextButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute
              (builder: (context) => LoginPage(),
              ),
            );
          },
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
          ),
          child: Text(
            'Giriş yaparak devam et',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
        ),
      ),
          ],
        ),
      );








  }





}