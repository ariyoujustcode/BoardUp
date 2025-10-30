import 'package:flutter/material.dart';
import '../Presenters/search_bar_page_presenter.dart';

class SearchBarPageView extends StatefulWidget {


  const SearchBarPageView({super.key, required String title});

  @override
  State<SearchBarPageView> createState() => _SearchBarPageState();



 
}

class _SearchBarPageState extends State<SearchBarPageView> {
  

  late final SearchPagePresenter presenter; 
  @override
  Widget build (BuildContext context) {
    return Scaffold( 
      appBar: AppBar(
        title: 
         
      
      ),

      body: 

        
    );
    
  }
}