import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/team_model.dart';
import '../providers/teams_provider.dart';
import '../utils/app_theme.dart';

class TeamsScreen extends StatefulWidget {
  const TeamsScreen({Key? key}) : super(key: key);

  @override
  _TeamsScreenState createState() => _TeamsScreenState();
}

class _TeamsScreenState extends State<TeamsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => 
      Provider.of<TeamsProvider>(context, listen: false).loadTeams());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Teams'),
        backgroundColor: AppTheme.getCategoryColor('sports'),
      ),
      body: Consumer<TeamsProvider>(
        builder: (context, teamsProvider, child) {
          if (teamsProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (teamsProvider.teams.isEmpty) {
            return const Center(child: Text('No teams found'));
          }
          
          return ListView.builder(
            itemCount: teamsProvider.teams.length,
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              TeamModel team = teamsProvider.teams[index];
              return _buildTeamCard(context, team);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTeamDialog(context),
        backgroundColor: AppTheme.getCategoryColor('sports'),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTeamCard(BuildContext context, TeamModel team) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          // Navigate to team details screen
        },
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 100,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
                gradient: LinearGradient(
                  colors: [
                    AppTheme.getCategoryColor('sports'),
                    AppTheme.getCategoryColor('sports').withOpacity(0.7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Center(
                child: Icon(
                  Icons.groups,
                  size: 40,
                  color: Colors.white,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    team.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sport: ${team.sport}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Members: ${team.members.length}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddTeamDialog(BuildContext context) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController sportController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Team'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Team Name'),
            ),
            TextField(
              controller: sportController,
              decoration: const InputDecoration(labelText: 'Sport'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (nameController.text.isNotEmpty && sportController.text.isNotEmpty) {
                final team = TeamModel(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text,
                  sport: sportController.text,
                  members: [],
                );
                Provider.of<TeamsProvider>(context, listen: false)
                    .addTeam(team);
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}