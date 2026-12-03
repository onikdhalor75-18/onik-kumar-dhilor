import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

void main() => runApp(const DeutschApp());

class DeutschApp extends StatelessWidget {
  const DeutschApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ONIK KUMAR DHILOR',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff2457a7)), useMaterial3: true),
    home: const HomePage(),
  );
}

class Lesson {
  final String level, title, german, english, hindi, tip;
  const Lesson(this.level, this.title, this.german, this.english, this.hindi, this.tip);
}
const lessons = <Lesson>[
  Lesson('A1','Greetings','Hallo! Wie geht es dir?','Hello! How are you?','नमस्ते! आप कैसे हैं?','“Wie geht es dir?” is informal. Use “Wie geht es Ihnen?” formally.'),
  Lesson('A1','Introduce yourself','Ich heiße ___. Ich komme aus Indien.','My name is ___. I come from India.','मेरा नाम ___ है। मैं भारत से हूँ।','“Ich” means I; “aus” means from.'),
  Lesson('A1','Numbers','eins, zwei, drei, vier, fünf','one, two, three, four, five','एक, दो, तीन, चार, पाँच','Practise saying each number aloud.'),
  Lesson('A2','Daily routine','Ich stehe um sieben Uhr auf.','I get up at seven o’clock.','मैं सात बजे उठता/उठती हूँ।','Separable verbs can split: aufstehen → ich stehe ... auf.'),
  Lesson('A2','At a shop','Wie viel kostet das?','How much does that cost?','यह कितने का है?','“das” means this/that here.'),
  Lesson('B1','Give an opinion','Meiner Meinung nach ist Deutsch interessant.','In my opinion, German is interesting.','मेरी राय में जर्मन दिलचस्प है।','“Meiner Meinung nach” is followed by the verb.'),
  Lesson('B1','Past experience','Ich habe gestern Deutsch gelernt.','I studied German yesterday.','मैंने कल जर्मन सीखी।','Many everyday past-tense sentences use haben + past participle.'),
  Lesson('B2','Make a case','Obwohl es schwierig ist, lerne ich jeden Tag.','Although it is difficult, I study every day.','हालाँकि यह कठिन है, मैं हर दिन पढ़ता/पढ़ती हूँ।','After obwohl, the conjugated verb goes to the end of its clause.'),
  Lesson('B2','Formal request','Könnten Sie mir bitte weiterhelfen?','Could you please help me?','क्या आप कृपया मेरी मदद कर सकते हैं?','“Könnten Sie” is a polite conditional request.'),
  Lesson('C1','Nuanced argument','Das hängt maßgeblich vom jeweiligen Kontext ab.','That depends largely on the particular context.','यह काफी हद तक संबंधित संदर्भ पर निर्भर करता है।','“maßgeblich” means substantially / significantly.'),
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  int tab = 0, completed = 0, lessonIndex = 0, quizIndex = 0, score = 0;
  String language = 'English + Hindi';
  final tts = FlutterTts();
  final speech = stt.SpeechToText();
  bool listening = false, quizDone = false;
  final chatInput = TextEditingController();
  final List<Map<String,String>> chat = [
    {'role':'tutor','text':'Hallo! I’m your German practice tutor. Ask me about a word, grammar, or try writing a German sentence.'}
  ];
  static const questions = [
    ('What does “Danke” mean?', ['Please','Thank you','Goodbye'], 1, 'Danke = Thank you.'),
    ('Choose “I come from India.”', ['Ich komme aus Indien.','Ich heiße Indien.','Ich bin Indien.'], 0, 'Ich komme aus Indien.'),
    ('What is the German word for “hello”?', ['Tschüss','Bitte','Hallo'], 2, 'Hallo = Hello.'),
    ('Which is “Good morning”?', ['Guten Morgen','Gute Nacht','Guten Abend'], 0, 'Guten Morgen = Good morning.'),
    ('“Ich lerne Deutsch” means…', ['I speak English','I am learning German','I live in Germany'], 1, 'Ich lerne Deutsch = I am learning German.'),
  ];

  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(() { completed = p.getInt('completed') ?? 0; language = p.getString('language') ?? language; });
  }
  Future<void> _complete() async {
    final p = await SharedPreferences.getInstance();
    completed = (completed + 1).clamp(0, lessons.length).toInt();
    await p.setInt('completed', completed);
    setState(() {});
  }
  String explain(Lesson l) => language == 'Hindi' ? l.hindi : language == 'English' ? l.english : '${l.english}\n${l.hindi}';
  Future<void> speak(String text) async {
    await tts.setLanguage('de-DE'); await tts.setSpeechRate(0.42); await tts.speak(text);
  }
  Future<void> startListening() async {
    final ok = await speech.initialize();
    if (!ok) { _toast('Speech recognition is unavailable on this device.'); return; }
    setState(() => listening = true);
    await speech.listen(localeId: 'de_DE', onResult: (r) => chatInput.text = r.recognizedWords);
  }
  Future<void> stopListening() async { await speech.stop(); setState(() => listening = false); }
  void _toast(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
  void sendChat() {
    final q = chatInput.text.trim(); if (q.isEmpty) return;
    setState(() {
      chat.add({'role':'you','text':q});
      chat.add({'role':'tutor','text':offlineReply(q)});
      chatInput.clear();
    });
  }
  String offlineReply(String q) {
    final s = q.toLowerCase();
    if (s.contains('hallo') || s.contains('hello')) return 'Sehr gut! “Hallo” means “Hello”. Try: Hallo, ich heiße ___.';
    if (s.contains('danke')) return 'Correct! “Danke” means “Thank you”. You can reply “Bitte” (you’re welcome).';
    if (s.contains('der') || s.contains('die') || s.contains('das')) return 'German nouns have grammatical gender: der (masculine), die (feminine), das (neuter). Learn each noun with its article, e.g. das Haus.';
    if (s.contains('ich')) return 'Good start! “Ich” means “I”. A simple pattern is subject + verb: Ich lerne Deutsch (I learn German).';
    return 'Nice attempt! I can help with basic vocabulary and grammar offline. Try asking about “der, die, das”, “Danke”, or “Ich lerne Deutsch”. For open-ended generative AI chat, an optional AI service and internet connection would be needed.';
  }

  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('🇩🇪 ONIK KUMAR DHILOR'), actions: [
      PopupMenuButton<String>(initialValue: language, onSelected: (v) async { setState(() => language = v); final p=await SharedPreferences.getInstance(); await p.setString('language',v); },
        itemBuilder: (_) => const [PopupMenuItem(value:'English + Hindi',child:Text('English + Hindi')),PopupMenuItem(value:'English',child:Text('English only')),PopupMenuItem(value:'Hindi',child:Text('Hindi only'))])
    ]),
    body: IndexedStack(index: tab, children: [home(), lessonsPage(), tutorPage(), quizPage(), progressPage()]),
    bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (v)=>setState(()=>tab=v), destinations: const [
      NavigationDestination(icon:Icon(Icons.home_outlined),label:'Home'),
      NavigationDestination(icon:Icon(Icons.menu_book_outlined),label:'Lessons'),
      NavigationDestination(icon:Icon(Icons.chat_bubble_outline),label:'AI Tutor'),
      NavigationDestination(icon:Icon(Icons.quiz_outlined),label:'Quiz'),
      NavigationDestination(icon:Icon(Icons.trending_up),label:'Progress'),
    ]),
  );

  Widget home() => ListView(padding: const EdgeInsets.all(16), children: [
    Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), color: Theme.of(context).colorScheme.primaryContainer), child: Column(crossAxisAlignment:CrossAxisAlignment.start, children: [
      const Text('Willkommen! 👋', style:TextStyle(fontSize:25,fontWeight:FontWeight.bold)),
      const SizedBox(height:8), const Text('Learn German from A1 to C1, one small step at a time.'),
      const SizedBox(height:14), LinearProgressIndicator(value: completed/lessons.length),
      const SizedBox(height:6), Text('$completed of ${lessons.length} lessons completed'),
    ])),
    const SizedBox(height:18), const Text('Your learning path',style:TextStyle(fontSize:19,fontWeight:FontWeight.bold)),
    for (final lv in ['A1','A2','B1','B2','C1']) Card(child:ListTile(leading:CircleAvatar(child:Text(lv)),title:Text('$lv German'),subtitle:Text(levelDescription(lv)),trailing:const Icon(Icons.chevron_right),onTap:()=>setState(()=>tab=1))),
    Card(child:ListTile(leading:const Icon(Icons.mic),title:const Text('Speaking practice'),subtitle:const Text('Say German words aloud and practise recognition'),onTap:()=>setState(()=>tab=2))),
  ]);
  String levelDescription(String lv) => {'A1':'Beginner: greetings and simple phrases','A2':'Elementary: everyday situations','B1':'Intermediate: opinions and experiences','B2':'Upper intermediate: detailed communication','C1':'Advanced: nuanced and fluent expression'}[lv]!;
  Widget lessonsPage() => ListView(padding:const EdgeInsets.all(16),children:[
    const Text('Lessons A1–C1',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
    const Text('Choose a lesson. Listen to the German, then mark it complete.'),
    const SizedBox(height:10),
    for(int i=0;i<lessons.length;i++) Card(child:ListTile(leading:CircleAvatar(child:Text(lessons[i].level)),title:Text(lessons[i].title),subtitle:Text(lessons[i].german,maxLines:1,overflow:TextOverflow.ellipsis),trailing:const Icon(Icons.chevron_right),onTap:()=>showLesson(i))),
  ]);
  void showLesson(int i) {
    final l=lessons[i];
    showModalBottomSheet(context:context,isScrollControlled:true,builder:(ctx)=>Padding(padding:EdgeInsets.fromLTRB(20,20,20,MediaQuery.of(ctx).viewInsets.bottom+24),child:SingleChildScrollView(child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[
      Text('${l.level} • ${l.title}',style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
      const SizedBox(height:14),Text(l.german,style:const TextStyle(fontSize:24,fontWeight:FontWeight.w600)),
      Align(alignment:Alignment.centerLeft,child:TextButton.icon(onPressed:()=>speak(l.german),icon:const Icon(Icons.volume_up),label:const Text('Listen to pronunciation'))),
      const Divider(),Text(explain(l),style:const TextStyle(fontSize:17)),
      const SizedBox(height:12),Text('Tutor tip: ${l.tip}'),
      const SizedBox(height:18),FilledButton.icon(onPressed:(){Navigator.pop(ctx);_complete();},icon:const Icon(Icons.check),label:const Text('Mark lesson complete')),
    ]))));
  }
  Widget tutorPage() => Column(children:[
    Container(width:double.infinity,padding:const EdgeInsets.all(16),color:Theme.of(context).colorScheme.surfaceContainer,child:const Text('Offline practice tutor • Ask a question or write a German sentence. This starter version uses guided responses, not a cloud AI model.')),
    Expanded(child:ListView(padding:const EdgeInsets.all(12),children:chat.map((m)=>Align(alignment:m['role']=='you'?Alignment.centerRight:Alignment.centerLeft,child:Container(margin:const EdgeInsets.symmetric(vertical:5),padding:const EdgeInsets.all(12),constraints:const BoxConstraints(maxWidth:310),decoration:BoxDecoration(color:m['role']=='you'?Theme.of(context).colorScheme.primaryContainer:Theme.of(context).colorScheme.surfaceContainerHighest,borderRadius:BorderRadius.circular(14)),child:Text(m['text']!)))).toList())),
    Padding(padding:const EdgeInsets.all(8),child:Row(children:[
      IconButton(onPressed:listening?stopListening:startListening,icon:Icon(listening?Icons.mic:Icons.mic_none),tooltip:'Speak in German'),
      Expanded(child:TextField(controller:chatInput,onSubmitted:(_)=>sendChat(),decoration:const InputDecoration(hintText:'Ask your German tutor…',border:OutlineInputBorder(),isDense:true))),
      IconButton(onPressed:sendChat,icon:const Icon(Icons.send)),
    ]))
  ]);
  Widget quizPage() {
    if(quizDone) return Center(child:Column(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.emoji_events,size:64),Text('Quiz complete!',style:Theme.of(context).textTheme.headlineSmall),Text('Your score: $score / ${questions.length}'),FilledButton(onPressed:()=>setState(() { quizDone=false; quizIndex=0; score=0; }),child:const Text('Try again'))]));
    final q=questions[quizIndex];
    return ListView(padding:const EdgeInsets.all(20),children:[
      Text('Quick German quiz • ${quizIndex+1}/${questions.length}',style:const TextStyle(fontWeight:FontWeight.bold)),
      const SizedBox(height:18),LinearProgressIndicator(value:(quizIndex+1)/questions.length),
      const SizedBox(height:24),Text(q.$1,style:const TextStyle(fontSize:23,fontWeight:FontWeight.bold)),
      const SizedBox(height:18),
      for(int i=0;i<q.$2.length;i++) Padding(padding:const EdgeInsets.only(bottom:10),child:OutlinedButton(onPressed:()=>setState((){if(i==q.$3)score++; if(quizIndex==questions.length-1){quizDone=true;}else{quizIndex++;}}),child:Padding(padding:const EdgeInsets.all(10),child:Text(q.$2[i])))),
      Text('Choose the best answer. Feedback and explanations can be expanded in the next version.'),
    ]);
  }
  Widget progressPage() => ListView(padding:const EdgeInsets.all(18),children:[
    const Text('Your progress',style:TextStyle(fontSize:23,fontWeight:FontWeight.bold)),
    const SizedBox(height:18),Text('$completed / ${lessons.length} lessons completed',style:const TextStyle(fontSize:18)),
    const SizedBox(height:10),LinearProgressIndicator(value:completed/lessons.length,minHeight:10),
    const SizedBox(height:20),const Text('Study tip',style:TextStyle(fontWeight:FontWeight.bold)),
    const Text('Practise for 15–20 minutes each day: learn a phrase, listen to it, say it aloud, and use it in a sentence.'),
    const SizedBox(height:16),OutlinedButton.icon(onPressed:()async{final p=await SharedPreferences.getInstance();await p.setInt('completed',0);setState(()=>completed=0);},icon:const Icon(Icons.restart_alt),label:const Text('Reset lesson progress')),
  ]);
}
