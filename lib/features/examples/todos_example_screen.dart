import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Example screen demonstrating Supabase integration
/// This follows the pattern from the Supabase Flutter tutorial
class TodosExampleScreen extends StatefulWidget {
  const TodosExampleScreen({super.key});

  @override
  State<TodosExampleScreen> createState() => _TodosExampleScreenState();
}

class _TodosExampleScreenState extends State<TodosExampleScreen> {
  // Query members from Supabase
  final _future = Supabase.instance.client.from('members').select();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Members List (Supabase)'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: FutureBuilder(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  const Text(
                    'Make sure you have run the SQL schema in Supabase',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          final members = snapshot.data as List<dynamic>;
          
          if (members.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline, size: 48, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No members found'),
                  SizedBox(height: 8),
                  Text(
                    'Add some members in your Supabase dashboard',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: members.length,
            itemBuilder: ((context, index) {
              final member = members[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    child: Text(
                      member['name']?.toString().substring(0, 1).toUpperCase() ?? '?',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(member['name'] ?? 'Unknown'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (member['email'] != null)
                        Text('📧 ${member['email']}'),
                      if (member['phone'] != null)
                        Text('📱 ${member['phone']}'),
                      Text('Role: ${member['role'] ?? 'N/A'}'),
                      Text('Status: ${member['status'] ?? 'N/A'}'),
                    ],
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '₱${(member['wallet_balance'] ?? 0).toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      const Text(
                        'Wallet',
                        style: TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                    ],
                  ),
                  isThreeLine: true,
                ),
              );
            }),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Refresh the data
          setState(() {});
        },
        child: const Icon(Icons.refresh),
      ),
    );
  }
}
