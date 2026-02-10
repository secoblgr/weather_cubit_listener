import 'package:flutter/material.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _key = GlobalKey<FormState>();
  String? city;
  AutovalidateMode autovalidateMode = AutovalidateMode.disabled;

  void _submit(){
    setState(() {
      autovalidateMode = AutovalidateMode.always;
    });
    final form = _key.currentState;

    if(form != null && form.validate()){
      form.save();
      Navigator.pop(context,city!.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Search")),
      body: Form(
        key: _key,
        autovalidateMode: autovalidateMode,
        child: Column(
          children: [
            SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextFormField(
                autofocus: true,
                style: TextStyle(fontSize: 20),
                decoration: InputDecoration(
                  label: Text("Search City"),
                  prefixIcon: Icon(Icons.search_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 2) {
                    return "City name must be longer";
                  }
                  return null;
                },
                onSaved: (value) {
                      city = value;
                },
              ),

            ),
            SizedBox(height: 20,),
            ElevatedButton(onPressed: _submit, child: Text("Search"))
          ],
        ),
      ),
    );
  }
}
