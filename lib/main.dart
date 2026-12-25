import 'package:flutter/material.dart';
import 'dart:async';
import 'package:yt_flutter_musicapi/yt_flutter_musicapi.dart';
import 'package:yt_flutter_musicapi/models/searchModel.dart';

void main()=>runApp(const SearchBarApp());

class SearchBarApp extends StatefulWidget {
  const SearchBarApp({super.key});

  @override
  State<SearchBarApp> createState() => _SearchBarAppState();
}

 
 Future <YTMusicResponse<List<SearchResult>>> AsyncMemoizer() async{
 await YtFlutterMusicapi().initialize(
  proxy:null,
  country: 'US',
  );
  final String input='Alan Walker Faded';
  final result= await YtFlutterMusicapi().searchMusic(
  query : input,
  limit: 5,
  audioQuality: AudioQuality.veryHigh,
  thumbQuality: ThumbnailQuality.veryHigh,
 );
  await for (final song in YtFlutterMusicapi().streamSearchResults(
  query: input,
  limit: 5,
  audioQuality: AudioQuality.veryHigh,
  thumbQuality: ThumbnailQuality.veryHigh,
)){
print(song);
}
  return result;

}  

class _SearchBarAppState extends State<SearchBarApp>{
  bool isDark = false;
  final _result = AsyncMemoizer();
  @override
  Widget build(BuildContext context){
  final ThemeData themeData = ThemeData(brightness: isDark? .dark : .light);
  return MaterialApp(
    theme: themeData,
    home: Scaffold(
      appBar: AppBar( title: const Text ('Search Bar Sample')),
      body: Padding(
        padding: const .all(8.0),
	child: SearchAnchor(
	  builder: (BuildContext context, SearchController controller){
           return SearchBar(
             controller: controller,
             padding: const WidgetStatePropertyAll<EdgeInsets>(EdgeInsets.symmetric(horizontal: 17.0),),
	     onTap:(){
             controller.openView();
},
             onChanged: (_){
             controller.openView();
},
             leading: const Icon(Icons.search),
             trailing: <Widget>[
               Tooltip(
                 message: 'Change brightness mode',
                 child: IconButton(
                   isSelected: isDark,
                   onPressed: (){
                     setState((){
                       isDark = !isDark;
                     });
                   },
                   icon: const Icon(Icons.wb_sunny_outlined),
                   selectedIcon: const Icon(Icons.brightness_2_outlined),
),
),
],
);
},
              
     suggestionsBuilder: (BuildContext context, SearchController controller){ 
return List<ListTile>.generate(5,(int index){
           final String item = _result.toString()+index.toString();
	   print(_result);
           return ListTile(
             title : Text(item),
             onTap: (){
               setState((){
                 controller.closeView(item);
                });
               },
              );
            });
},
),
),
),
);
}
}

