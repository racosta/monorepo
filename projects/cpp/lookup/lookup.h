#pragma once

#include <string>

#include "sqlite3.h"

namespace projects::cpp::lookup {

class LookupEngine {
public:
  LookupEngine(const std::string &filename, bool writable);

  virtual ~LookupEngine();

  void addEntry(const std::string &word);

  int checkEntry(const std::string &word);

private:
  sqlite3 *_database;
  sqlite3_stmt *_addStatement;
  sqlite3_stmt *_checkStatement;
  void checkSqlite(int rc);
};

} // namespace projects::cpp::lookup
