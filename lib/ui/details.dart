import 'package:chat_gpt/domain/apis/navigator.dart';
import 'package:chat_gpt/main.dart';
import 'package:flutter/material.dart';

class DetailsPage extends StatelessWidget {
  const DetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('DETAILS'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => appRouterProvider(context).back(),
        ),
      ),
      body: Center(
        child: Placeholder(
          child: Text('To be implemented'),
        ),
      ),
    );
  }
}
