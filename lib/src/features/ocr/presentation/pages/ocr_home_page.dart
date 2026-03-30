import 'package:flutter/material.dart';

import 'image_ocr_page.dart';
import 'realtime_ocr_page.dart';

class OcrHomePage extends StatelessWidget {
  const OcrHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Vision OCR Pro'),
          bottom: const TabBar(
            tabs: <Tab>[
              Tab(icon: Icon(Icons.image_search), text: 'Image OCR'),
              Tab(icon: Icon(Icons.videocam), text: 'Live OCR'),
            ],
          ),
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                Color(0xFF0B132B),
                Color(0xFF1C2541),
                Color(0xFF3A506B),
              ],
            ),
          ),
          child: const TabBarView(
            children: <Widget>[
              DecoratedBox(
                decoration: BoxDecoration(color: Color(0xFFF8FBFF)),
                child: ImageOcrPage(),
              ),
              RealtimeOcrPage(),
            ],
          ),
        ),
      ),
    );
  }
}
