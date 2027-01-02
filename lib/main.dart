import 'package:flutter/material.dart';
import 'dart:async';
import 'package:yt_flutter_musicapi/yt_flutter_musicapi.dart';
import 'package:yt_flutter_musicapi/models/searchModel.dart';
import 'package:flutter_audio_output/flutter_audio_output.dart';


void main()=>runApp(const SearchBarApp());

class SearchBarApp extends StatefulWidget {
  const SearchBarApp({super.key});

  @override
  State<SearchBarApp> createState() => _SearchBarAppState();
}


 class _SearchBarAppState extends State<SearchBarApp>{
  bool isDark = false;

  Map<String, dynamic> _castToStringDynamicMap(dynamic value) {
    if (value == null) {
      return <String, dynamic>{};
    }

    if (value is Map<String, dynamic>) {
      // Already the correct type, but recursively cast nested values
      return value.map((key, val) => MapEntry(key, _castDynamicValue(val)));
    }

    if (value is Map) {
      // Convert to Map<String, dynamic> and recursively cast nested values
      return value
          .map((key, val) => MapEntry(key.toString(), _castDynamicValue(val)));
    }

    // If it's not a Map, return empty map (shouldn't happen in normal cases)
    debugPrint('Warning: Expected Map but got ${value.runtimeType}: $value');
    return <String, dynamic>{};
  }

  dynamic _castDynamicValue(dynamic value) {
    if (value == null) {
      return null;
    }

    if (value is List) {
      // Recursively cast list items
      return value.map((item) => _castDynamicValue(item)).toList();
    }

    if (value is Map) {
      // Recursively cast map values
      return value
          .map((key, val) => MapEntry(key.toString(), _castDynamicValue(val)));
    }

    // For primitive types (String, int, double, bool), return as-is
    return value;
  }


  Future<YTMusicResponse<List<SearchResult>>> GetSongList( String input) async{
  YtFlutterMusicapi _api = new YtFlutterMusicapi();
 await _api.initialize(
  proxy:null,
  country: 'US',
  );
   return await (const result in _api.searchMusic(
  query : input,
  limit: 5,
  audioQuality: AudioQuality.veryHigh,
  thumbQuality: ThumbnailQuality.veryHigh,
 ));
  }  

  bool success = false;

  listen()async{
 final currentOutput = await FlutterAudioOutput.getCurrentOutput();
  print('Current Output: ${currentOutput.name} ${currentOutput.port}');
  final availableDevices = await FlutterAudioOutput.getAvailableInputs();
  for(final device in availableDevices){
  print( 'Available: ${device.name} (${device.port})');
  }
  final success = await FlutterAudioOutput.changeToSpeaker();
  if(success){
  print('Successfully switched to speaker');
  }
  await FlutterAudioOutput.release();
  }
constructor(){
print("init class");

  }


  @override
  Widget build(BuildContext context){
  final ThemeData themeData = ThemeData(brightness: isDark? .dark : .light);
  
  return MaterialApp(
    theme: themeData,
    home: Scaffold(
      appBar: AppBar( title: const Text ('Song Search')),
      body: Padding(
        padding: const .all(7.0),
	child: SearchAnchor(
	  builder: (BuildContext context, SearchController controller){
           return SearchBar(
             controller: controller,
             padding: const WidgetStatePropertyAll<EdgeInsets>(EdgeInsets.symmetric(horizontal: 18.0),),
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
           final dynamic _result = GetSongList('Alan Walker Faded');
           final String item;
	   final List<dynamic> Songs;
	   if( _result is Map<String, dynamic>){
           Songs = _result.data ?? [];
	   item = Songs[index].title;
	   }
	   else {
           item = (this._castToStringDynamicMap(_result))[index].title; 
	   }
	   print(item);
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

