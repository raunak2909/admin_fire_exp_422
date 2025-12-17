import 'package:admin_fire_exp_422/firebase_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: AddCatPage(),
    );
  }
}

class AddCatPage extends StatefulWidget {
  @override
  State<AddCatPage> createState() => _AddCatPageState();
}

class _AddCatPageState extends State<AddCatPage> {
  var catNameController = TextEditingController();

  FirebaseFirestore? firebaseFirestore;

  CollectionReference? catRef;

  @override
  void initState() {
    super.initState();
    firebaseFirestore = FirebaseFirestore.instance;
    catRef = firebaseFirestore!
        .collection("category");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Cat'),
      ),
      body: Column(
        children: [
          Expanded(child: Column(
            children: [
              TextField(
                controller: catNameController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(21)
                  ),
                  hintText: 'Enter Cat Name',
                ),
              ),
              SizedBox(
                height: 11,
              ),
              OutlinedButton(onPressed: (){
                catRef!.add({
                  "id" : DateTime.now().millisecondsSinceEpoch,
                  "name" : catNameController.text,
                  "imgUrl" : "https://png.pngtree.com/png-vector/20230808/ourmid/pngtree-grocery-bag-clipart-grocery-bag-with-vegetables-cartoon-vector-png-image_6866175.png"
                });
              }, child: Text("Add"))
            ],
          )),
          Expanded(child: catRef != null
              ? StreamBuilder<QuerySnapshot>(
            stream: catRef!.snapshots(),
            builder: (_, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }

              if (snap.hasError) {
                return Center(child: Text("${snap.error}"));
              }

              if (snap.hasData) {
                return snap.data!.docs.isNotEmpty
                    ? ListView.builder(
                  itemCount: snap.data!.docs.length,
                  itemBuilder: (_, index) {
                    Map<String, dynamic> data =
                    snap.data!.docs[index].data()
                    as Map<String, dynamic>;
                    return ListTile(
                      leading: Image.network(data["imgUrl"]),
                      title: Text(data["name"]),
                      //subtitle: Text(data["price"].toString()),
                    );
                  },
                )
                    : Center(child: Text('No Data Found'));
              }

              return Container();
            },
          )
              : Center(child: CircularProgressIndicator()),),
        ],
      ),
    );
  }
}

