import 'package:flutter/material.dart';

class EventFormPage extends StatelessWidget {
  const EventFormPage({this.eventId, super.key});

  /// null = create new event, non-null = edit existing event.
  final String? eventId;

  @override
  Widget build(BuildContext context) {
    final isEditing = eventId != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? '編輯事件' : '新增事件')),
      body: Center(
        child: Text('EventFormPage (${isEditing ? 'edit: $eventId' : 'new'}) — coming in EPIC-02'),
      ),
    );
  }
}
