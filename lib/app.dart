
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'CRUD/crud.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CRUD Api',
      home: CRUD(),
    );
  }
}
