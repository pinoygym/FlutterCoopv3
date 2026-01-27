import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:drift/drift.dart' as drift;
import '../../database/schema.dart';
import 'add_proposal_screen.dart';

class ProposalListScreen extends StatelessWidget {
  const ProposalListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final database = Provider.of<AppDatabase>(context);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddProposalScreen()),
          );
        },
        child: const Icon(Icons.add_comment),
      ),
      body: StreamBuilder<List<drift.TypedResult>>(
        stream: (database.select(database.proposals)
          ..orderBy([(t) => drift.OrderingTerm(expression: t.createdAt, mode: drift.OrderingMode.desc)]))
          .join([
            drift.innerJoin(database.members, database.members.id.equalsExp(database.proposals.authorId))
          ])
          .watch(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final rows = snapshot.data ?? [];
          
          if (rows.isEmpty) {
            return const Center(child: Text('No proposals yet.'));
          }

          return ListView.builder(
            itemCount: rows.length,
            itemBuilder: (context, index) {
              final row = rows[index];
              final proposal = row.readTable(database.proposals);
              final author = row.readTable(database.members);

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.article),
                  title: Text(proposal.title),
                  subtitle: Text('By: ${author.name}\nStatus: ${proposal.status}'),
                  isThreeLine: true,
                  onTap: () {
                     // View details
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
