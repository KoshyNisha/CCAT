import 'package:flutter/widgets.dart';

class UpdatePost {
  const UpdatePost({
    required this.category,
    required this.date,
    required this.title,
    required this.excerpt,
    required this.image,
  });

  final String category;
  final String date;
  final String title;
  final String excerpt;
  final ImageProvider image;
}

// Shared local examples used by Home and News until the WordPress posts feed
// is connected.
const latestUpdates = [
  UpdatePost(
    category: 'Announcement',
    date: 'Feb 12, 2026',
    title: 'CCAT Launches 2026 Southeast Asia Regional Initiative',
    excerpt:
        'Expanding our collaborative network to foster eco-centric creative '
        'practices and regional policy engagement across SEA.',
    image: AssetImage('assets/images/placeholder_photo.jpg'),
  ),
  UpdatePost(
    category: 'Insights',
    date: 'Jan 28, 2026',
    title: 'Localizing Climate Action in Thai Cultural Institutions',
    excerpt:
        'How Thai art centers and creative hubs are integrating sustainable '
        'operational strategies into their programming.',
    image: AssetImage('assets/images/placeholder_photo.jpg'),
  ),
  UpdatePost(
    category: 'Community',
    date: 'Jan 15, 2026',
    title: 'Recap: Creative Climate Action Toolkit Workshop',
    excerpt:
        'Highlights and key takeaways from our collaborative workshop with '
        'Bangkok-based creative professionals.',
    image: AssetImage('assets/images/placeholder_photo.jpg'),
  ),
];
