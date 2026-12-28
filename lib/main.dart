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
  YtFlutterMusicapi _api = new YtFlutterMusicapi();
Future <YTMusicResponse<List<SearchResult>>> GetSongList( String input) async{

  final result= await this._api.searchMusic(
  query : input,
  limit: 5,
  audioQuality: AudioQuality.veryHigh,
  thumbQuality: ThumbnailQuality.veryHigh,
 );

  return result;
}  
initAPI()async{
 await this._api.initialize(
  proxy:null,
  country: 'US',
  );
}
  listen()async{
 final currentOutput = await FlutterAudioOutput.getCurrentOutput();
  print('Current Output: ${currentOutput.name} (${currentOutput.port})');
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

           final dynamic result = GetSongList('Alan Walker Faded');
	   final List<dynamic> Songs;
	   if( result is Map<String, dynamic>){
           Songs = result['data'] ?? result['result'] ?? [];
	   }
	   else if (result is List){
           Songs = result;
	   }
	   else{
           throw Exception('Unhandled response type : ${result.runtimeType}');
	   }

           final String item = Songs[index].title ;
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

