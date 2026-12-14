import 'package:chat_gpt/domain/apis/navigator.dart';
import 'package:chat_gpt/ui/history.dart';
import 'package:chat_gpt/main.dart';
import 'package:flutter/material.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const HistoryDrawer(),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(8),
            child: SearchBar(
              hintText: 'Search',
              leading: BackButton(
                onPressed: () => appRouterProvider(context).back(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
