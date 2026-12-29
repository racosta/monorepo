#include "projects/cpp/lookup/lookup.h"

#include <filesystem>
#include <string>

#include <gtest/gtest.h>

using namespace projects::cpp::lookup;

TEST(LookupEngineTest, CreateAndDestroy) {
  LookupEngine const engine(":memory:", true);
  // No exception, no problem
}

TEST(LookupEngineTest, PersistsFile) {
  std::string const tempFileName = "testdb.db";
  {
    LookupEngine engine(tempFileName, true);
    engine.addEntry("Bazel");
  }
  std::filesystem::path const f{tempFileName};
  EXPECT_TRUE(std::filesystem::exists(f));
  std::filesystem::remove(f);
}

TEST(LookupEngineTest, AddWord) {
  LookupEngine engine(":memory:", true);
  EXPECT_EQ(engine.checkEntry("Bazel"), 0);
  engine.addEntry("Bazel");
  EXPECT_EQ(engine.checkEntry("Bazel"), 1);
}

TEST(LookupEngineTest, AddingWords) {
  LookupEngine engine(":memory:", true);
  engine.addEntry("air");
  engine.addEntry("water");
  engine.addEntry("fire");
  EXPECT_EQ(engine.checkEntry("air"), 1);
  EXPECT_EQ(engine.checkEntry("water"), 1);
  EXPECT_EQ(engine.checkEntry("fire"), 1);
  EXPECT_EQ(engine.checkEntry("dfbubu"), 0);
}

TEST(LookupEngineTest, CheckSqliteErrorOnReadOnlyCreate) {
  // Opening an in-memory database as read-only succeeds,
  // but CREATE TABLE in the constructor fails and triggers checkSqlite().
  EXPECT_THROW(LookupEngine(":memory:", false), std::runtime_error);
}

TEST(LookupEngineTest, CheckSqliteErrorOnMissingFile) {
  EXPECT_THROW(LookupEngine("does_not_exist.db", false), std::runtime_error);
}
