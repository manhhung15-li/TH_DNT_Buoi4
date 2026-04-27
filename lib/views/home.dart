import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:baithuchanh4/controllers/auth_services.dart';
import 'package:baithuchanh4/controllers/crud_services.dart';
import 'package:baithuchanh4/views/update_contact.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  late Stream<QuerySnapshot> _stream;
  final TextEditingController _searchController = TextEditingController();

  void initState() {
    super.initState();
    _stream = CRUDService().getContacts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Contacts"),
        actions: [
          IconButton(
            onPressed: () {
              AuthService().logout().then((value) {
                if (!mounted) return;
                Navigator.pushReplacementNamed(context, "/login");
              });
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.pushNamed(context, "/add");
          if (result == true && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Thêm danh bạ thành công!"),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 2),
              ),
            );
          }
        },
        child: const Icon(Icons.person_add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextFormField(
              controller: _searchController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                label: Text("Search by name"),
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                setState(() {
                  _stream = CRUDService().getContacts(searchQuery: value);
                });
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _stream,
              builder:
                  (
                    BuildContext context,
                    AsyncSnapshot<QuerySnapshot> snapshot,
                  ) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return const Center(child: Text("Something went wrong"));
                    }

                    if (snapshot.data!.docs.isEmpty) {
                      return const Center(child: Text("No Contacts Found"));
                    }

                    return ListView.builder(
                      itemCount: snapshot.data!.docs.length,
                      itemBuilder: (context, index) {
                        var contact = snapshot.data!.docs[index];

                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.orange.shade200,
                            child: Text(
                              contact["name"][0].toUpperCase(),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          title: Text(contact["name"]),
                          subtitle: Text(contact["phone"]),

                          trailing: const Icon(Icons.call),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => UpdateContact(
                                  docID: contact.id,
                                  name: contact["name"],
                                  phone: contact["phone"],
                                  email: contact["email"],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
            ),
          ),
        ],
      ),
    );
  }
}
