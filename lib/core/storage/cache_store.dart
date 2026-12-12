/// Где лежит кэш. Репозиторий знает только этот интерфейс.
abstract interface class CacheStore {
  Future<String?> read(String name);
  Future<void> write(String name, String content);
}