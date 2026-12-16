#include "projects/cpp/lookup/lookup.h"

namespace projects::cpp::lookup {

void LookupEngine::checkSqlite(int rc) {
  if (rc != SQLITE_OK) {
    std::string msg = "sqlite3 error, ";
    msg.append(sqlite3_errmsg(_database));
    throw std::runtime_error(msg);
  }
}

LookupEngine::LookupEngine(const std::string &filename, bool writable) {
  int const flags = writable ? SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE
                             : SQLITE_OPEN_READONLY;

  checkSqlite(sqlite3_open_v2(filename.c_str(), &_database, flags, nullptr));

  char *errorMessage = nullptr;
  checkSqlite(sqlite3_exec(_database,
                           "CREATE TABLE IF NOT EXISTS words (word varchar);",
                           nullptr, nullptr, &errorMessage));
  // TODO sqlite3_free(ErrMsg) if an error occurred

  const char **tail = nullptr;

  checkSqlite(sqlite3_prepare_v3(
      _database, "insert into words values (?);", -1, 0, &_addStatement,
      tail /* OUT: Pointer to unused portion of zSql */));

  checkSqlite(sqlite3_prepare_v3(
      _database, "select count(*) from words where word=?;", -1, 0,
      &_checkStatement, tail /* OUT: Pointer to unused portion of zSql */));
}

LookupEngine::~LookupEngine() {
  sqlite3_finalize(_addStatement);
  sqlite3_finalize(_checkStatement);
  sqlite3_close(_database);
}

void LookupEngine::addEntry(const std::string &word) {
  // A better-written class would return an application-level semantic
  // exception if this is called when not in writable mode, or better
  // yet, have a separate class for writable
  checkSqlite(sqlite3_bind_text(_addStatement, 1, word.c_str(), word.length(),
                                SQLITE_TRANSIENT));
  sqlite3_step(_addStatement);
  checkSqlite(sqlite3_reset(_addStatement));
}

int LookupEngine::checkEntry(const std::string &word) {
  checkSqlite(sqlite3_bind_text(_checkStatement, 1, word.c_str(), word.length(),
                                SQLITE_TRANSIENT));
  sqlite3_step(_checkStatement); // first result row
  int const retVal = sqlite3_column_int(_checkStatement, 0);
  sqlite3_step(_checkStatement); // at the end
  checkSqlite(sqlite3_reset(_checkStatement));

  return retVal;
}

} // namespace projects::cpp::lookup
