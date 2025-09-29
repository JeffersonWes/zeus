import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/models/request_model.dart';

class RequestTimeline extends StatelessWidget {
  final Request request;

  const RequestTimeline({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final events = _buildTimelineEvents();

    return Column(
      children: events.map((event) => _buildTimelineItem(context, event)).toList(),
    );
  }

  List<TimelineEvent> _buildTimelineEvents() {
    final events = <TimelineEvent>[];

    // Submitted event
    events.add(TimelineEvent(
      title: 'Request Submitted',
      description: 'Request created by ${request.studentName}',
      timestamp: request.createdAt,
      icon: Icons.send,
      color: Colors.blue,
      isCompleted: true,
    ));

    // Current status event
    if (request.status == 'pending') {
      events.add(TimelineEvent(
        title: 'Pending Approval',
        description: 'Waiting for review',
        timestamp: null,
        icon: Icons.pending,
        color: Colors.orange,
        isCompleted: false,
      ));
    } else if (request.status == 'approved') {
      events.add(TimelineEvent(
        title: 'Request Approved',
        description: 'Request has been approved',
        timestamp: request.updatedAt,
        icon: Icons.check_circle,
        color: Colors.green,
        isCompleted: true,
      ));
      events.add(TimelineEvent(
        title: 'Completed',
        description: 'Request processing complete',
        timestamp: request.updatedAt,
        icon: Icons.done_all,
        color: Colors.green,
        isCompleted: true,
      ));
    } else if (request.status == 'rejected') {
      events.add(TimelineEvent(
        title: 'Request Rejected',
        description: 'Request has been rejected',
        timestamp: request.updatedAt,
        icon: Icons.cancel,
        color: Colors.red,
        isCompleted: true,
      ));
    }

    return events;
  }

  Widget _buildTimelineItem(BuildContext context, TimelineEvent event) {
    final theme = Theme.of(context);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline indicator
          Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: event.isCompleted
                      ? event.color.withOpacity(0.1)
                      : Colors.grey.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: event.isCompleted ? event.color : Colors.grey,
                    width: 2,
                  ),
                ),
                child: Icon(
                  event.icon,
                  color: event.isCompleted ? event.color : Colors.grey,
                  size: 20,
                ),
              ),
              Expanded(
                child: Container(
                  width: 2,
                  color: event.isCompleted ? event.color.withOpacity(0.3) : Colors.grey.withOpacity(0.3),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          // Event details
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: event.isCompleted ? Colors.black : Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    event.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: event.isCompleted ? Colors.grey[700] : Colors.grey,
                    ),
                  ),
                  if (event.timestamp != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('MMM dd, yyyy hh:mm a').format(event.timestamp!),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey[500],
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TimelineEvent {
  final String title;
  final String description;
  final DateTime? timestamp;
  final IconData icon;
  final Color color;
  final bool isCompleted;

  TimelineEvent({
    required this.title,
    required this.description,
    this.timestamp,
    required this.icon,
    required this.color,
    required this.isCompleted,
  });
}
