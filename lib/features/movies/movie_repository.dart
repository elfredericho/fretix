import '../../core/supabase_client.dart';
import '../../core/models/movie.dart';

class MovieRepository {
  Future<List<Movie>> nowShowing() => _byStatus('now');
  Future<List<Movie>> comingSoon() => _byStatus('soon');

  Future<List<Movie>> _byStatus(String status) async {
    final rows = await supabase.from('movies').select().eq('status', status);
    return rows.map(Movie.fromMap).toList();
  }
}
