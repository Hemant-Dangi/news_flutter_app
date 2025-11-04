import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(MyApp());

class News {
  final String title;
  final String image;
  final String content;
  final String url;

  News({
    required this.title,
    required this.image,
    required this.content,
    required this.url,
  });

  factory News.fromJson(Map<String, dynamic> json) {
    return News(
      title: json['title'] ?? 'No Title',
      image: json['urlToImage'] ??
          'https://via.placeholder.com/150x100.png?text=No+Image',
      content: json['content'] ?? 'No Content Available',
      url: json['url'] ?? '',
    );
  }
}

class NewsCard extends StatelessWidget {
  final News news;

  const NewsCard({Key? key, required this.news}) : super(key: key);

  Future<void> _launchURL(String url) async {
    final Uri _url = Uri.parse(url);
    if (!await launchUrl(_url, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.all(8.0),
      child: ExpansionTile(
        leading: Image.network(
          news.image,
          width: 80,
          height: 80,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
          const Icon(Icons.broken_image, size: 50, color: Colors.grey),
        ),
        title: Text(
          news.title,
          style: const TextStyle(
            color: Colors.green,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Text(
              news.content,
              style: const TextStyle(fontSize: 15.0),
            ),
          ),
          InkWell(
            child: const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: Text(
                "Read More",
                style: TextStyle(
                  color: Colors.blue,
                  height: 1.5,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            onTap: () => _launchURL(news.url),
          ),
        ],
      ),
    );
  }
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  List<News> _news = [];
  bool _isLoading = true;
  String? _error;
  String _selectedCategory = "technology";

  final List<String> _categories = [
    "technology",
    "business",
    "sports",
    "science",
    "health",
    "entertainment",
  ];

  @override
  void initState() {
    super.initState();
    _getNewsData();
  }

  Future<void> _getNewsData() async {
    const String apiKey = "3377f4e426f3442b88c68bd0213a859e";
    final String urlString =
        "https://newsapi.org/v2/top-headlines?country=us&category=$_selectedCategory&apiKey=$apiKey";

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await http.get(Uri.parse(urlString));
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        if (jsonData['articles'] != null) {
          final List<dynamic> articles = jsonData['articles'];
          setState(() {
            _news = articles.map((json) => News.fromJson(json)).toList();
            _isLoading = false;
          });
        } else {
          setState(() {
            _error = 'No articles found.';
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _error = 'Failed to load news. (${response.statusCode})';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error fetching data: $e';
        _isLoading = false;
      });
    }
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = category == _selectedCategory;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ChoiceChip(
              label: Text(category.toUpperCase()),
              selected: isSelected,
              selectedColor: Colors.green,
              backgroundColor: Colors.white,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
                fontWeight: FontWeight.bold,
              ),
              onSelected: (selected) {
                setState(() {
                  _selectedCategory = category;
                });
                _getNewsData();
              },
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GFG News Reader App',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color.fromARGB(255, 202, 242, 203),
        appBar: AppBar(
          title: const Text('GFG News Reader App'),
          backgroundColor: Colors.green,
          centerTitle: true,
        ),
        body: Column(
          children: [
            const SizedBox(height: 8),
            _buildCategoryChips(),
            const SizedBox(height: 8),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _getNewsData,
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                    ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Text(
                          _error!,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.red,
                          ),
                        ),
                      ),
                    ),
                  ],
                )
                    : ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: _news.length,
                  itemBuilder: (context, index) {
                    return NewsCard(news: _news[index]);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
