import 'package:flutter/material.dart';
import '../Presenters/search_bar_page_presenter.dart';

class SearchBarPageView extends StatefulWidget {


  const SearchBarPageView({super.key, required String title});

  @override
  State<SearchBarPageView> createState() => _SearchBarPageState();



 
}

class _SearchBarPageState extends State<SearchBarPageView> {
  

  late bool titleCheck; 

  late final SearchPagePresenter _presenter; 
  @override
  Widget build (BuildContext context) {
    return Scaffold( 
      appBar: AppBar(
        title: 
         
      
      ),

      body: Padding(


        padding: const EdgeInsets.all(20.0),
        child: Center(
          child: Column(
            children: [
              TextField(
                onChanged: //add function in presenter and model for finding titles. 
                
                ), 

              Text( 
                'Search by: ',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),

              Checkbox(value: titleCheck, onChanged: , semanticLabel: 'Games', ),

              Checkbox(value: titleCheck, onChanged: , semanticLabel: 'Users', ),

              Checkbox(value: titleCheck, onChanged: , semanticLabel: 'Event Titles', ),

              Checkbox(value: titleCheck, onChanged: , semanticLabel: 'Event dates', ),

              Checkbox(value: titleCheck, onChanged: , semanticLabel: 'Games', ),
              
              
          ],),)
          

        


        )

        
    );
    
  }
}