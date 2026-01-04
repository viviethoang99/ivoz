import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ivoz/screens/home_page.dart';
import 'package:ivoz/screens/thread_list_screen_new.dart';
import 'package:ivoz/screens/user_post_screen.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const HomePage(),
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/thread':
            final args = settings.arguments;
            if (args is Map) {
              final url = (args['url'] ?? args['path'])?.toString() ?? '';
              final title = (args['title'])?.toString() ?? '';
              return MaterialPageRoute(
                builder: (_) => UserPostScreen(userUrl: url, userName: title),
                settings: settings,
              );
            }
            return null;

          case '/forum':
            final args = settings.arguments;
            if (args is Map) {
              final path =
                  (args['path'] ?? args['forumPath'])?.toString() ?? '';
              final title =
                  (args['title'] ?? args['forumTitle'])?.toString() ?? '';
              return MaterialPageRoute(
                builder: (_) =>
                    ThreadListScreenNew(forumPath: path, forumTitle: title),
                settings: settings,
              );
            }
            return null;

          case '/home':
            return MaterialPageRoute(
              builder: (_) => const HomePage(),
              settings: settings,
            );

          default:
            return null;
        }
      },
    );
  }
}
