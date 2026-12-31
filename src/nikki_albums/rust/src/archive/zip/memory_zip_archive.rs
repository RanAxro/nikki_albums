use std::fs;
use std::io::Cursor;
use std::path::{Path, PathBuf};

use flutter_rust_bridge::frb;

use crate::archive::archive::{Archive, ArchiveMemory};
use crate::archive::error::ArchiveError;
use crate::archive::file::ArchiveFileStat;

use super::zip_archive::{extract_plans_sequential, preflight_entries, read_entry};


/// A ZIP archive whose complete byte representation lives in memory.
///
/// The owned `Cursor<Vec<u8>>` allows the underlying reader to seek without
/// turning the archive into a temporary file. Converting to or from bytes
/// transfers the allocation instead of copying it.
#[frb(opaque)]
pub struct MemoryZipArchive{
  z_archive: zip::ZipArchive<Cursor<Vec<u8>>>,
}

impl MemoryZipArchive{
  /// Create a valid empty ZIP archive in memory.
  pub fn new() -> Result<Self, ArchiveError>{
    let writer = zip::ZipWriter::new(Cursor::new(Vec::new()));
    Self::from_cursor(writer.finish()?)
  }

  fn from_cursor(cursor: Cursor<Vec<u8>>) -> Result<Self, ArchiveError>{
    let z_archive = zip::ZipArchive::new(cursor)?;
    Ok(Self{ z_archive })
  }

  fn prepare_extraction(
    &mut self,
    file_numbers: &[usize],
    directory: &Path,
    overwrite: bool,
    allow_encrypted: bool,
  ) -> Result<Vec<super::zip_archive::PlannedEntry>, ArchiveError>{
    preflight_entries(
      &mut self.z_archive,
      file_numbers,
      directory,
      overwrite,
      allow_encrypted,
    )
  }

  fn extract_multi_impl(
    &mut self,
    file_numbers: Vec<usize>,
    directory: PathBuf,
    overwrite: bool,
    password: Option<String>,
  ) -> Result<(), ArchiveError>{
    if file_numbers.is_empty() {
      return Ok(());
    }

    let plans = self.prepare_extraction(&file_numbers, &directory, overwrite, password.is_some())?;
    if plans.iter().any(|plan| plan.is_symlink) {
      return Err(ArchiveError::InvalidEntryName);
    }
    if password.as_deref() == Some("") && plans.iter().any(|plan| plan.is_encrypted) {
      return Err(ArchiveError::PasswordRequired);
    }

    extract_plans_sequential(
      &mut self.z_archive,
      &directory,
      plans,
      overwrite,
      password.as_deref(),
    )
  }
}

impl ArchiveMemory for MemoryZipArchive{
  fn from_bytes(bytes: Vec<u8>) -> Result<Self, ArchiveError>{
    Self::from_cursor(Cursor::new(bytes))
  }

  fn to_bytes(&self) -> Vec<u8>{
    self.z_archive.clone().into_inner().into_inner()
  }

  fn into_bytes(self) -> Vec<u8>{
    self.z_archive.into_inner().into_inner()
  }
}

impl Archive for MemoryZipArchive{
  fn len(&self) -> usize{
    self.z_archive.len()
  }

  fn comment(&self) -> String{
    String::from_utf8_lossy(self.z_archive.comment()).into_owned()
  }

  fn filenames(&self) -> Vec<String>{
    self.z_archive.file_names().map(str::to_owned).collect()
  }

  fn index_of(&self, name: &str) -> Option<usize>{
    self.z_archive.index_for_name(name)
  }

  fn stat_by_index(&mut self, file_number: usize) -> Result<ArchiveFileStat, ArchiveError>{
    let file = self.z_archive.by_index_raw(file_number)?;
    Ok(ArchiveFileStat::from_zip_file(&file))
  }

  fn read_by_index(&mut self, file_number: usize) -> Result<Vec<u8>, ArchiveError>{
    let mut file = self.z_archive.by_index(file_number)?;
    read_entry(&mut file)
  }

  fn read_by_index_with_password(
    &mut self,
    file_number: usize,
    password: String,
  ) -> Result<Vec<u8>, ArchiveError>{
    let mut file = self
      .z_archive
      .by_index_decrypt(file_number, password.as_bytes())?;
    read_entry(&mut file)
  }

  fn extract_by_index(
    &mut self,
    file_number: usize,
    destination: String,
    overwrite: bool,
  ) -> Result<(), ArchiveError>{
    let mut file = self.z_archive.by_index(file_number)?;
    super::zip_archive::extract_entry_to(&mut file, Path::new(&destination), overwrite)
  }

  fn extract_by_index_with_password(
    &mut self,
    file_number: usize,
    destination: String,
    overwrite: bool,
    password: String,
  ) -> Result<(), ArchiveError>{
    let mut file = self
      .z_archive
      .by_index_decrypt(file_number, password.as_bytes())?;
    super::zip_archive::extract_entry_to(&mut file, Path::new(&destination), overwrite)
  }

  fn extract_multi_by_index(
    &mut self,
    file_numbers: Vec<usize>,
    directory: String,
    overwrite: bool,
  ) -> Result<(), ArchiveError>{
    self.extract_multi_impl(file_numbers, PathBuf::from(directory), overwrite, None)
  }

  fn extract_multi_by_index_with_password(
    &mut self,
    file_numbers: Vec<usize>,
    directory: String,
    overwrite: bool,
    password: String,
  ) -> Result<(), ArchiveError>{
    self.extract_multi_impl(
      file_numbers,
      PathBuf::from(directory),
      overwrite,
      Some(password),
    )
  }

  fn extract_all(&mut self, directory: String, overwrite: bool) -> Result<(), ArchiveError>{
    let directory = PathBuf::from(directory);
    let file_numbers: Vec<_> = (0..self.len()).collect();
    let plans = self.prepare_extraction(&file_numbers, &directory, overwrite, false)?;

    fs::create_dir_all(&directory)?;
    if plans.iter().any(|plan| plan.is_symlink) {
      self.z_archive.extract(&directory)?;
      Ok(())
    }else{
      extract_plans_sequential(&mut self.z_archive, &directory, plans, overwrite, None)
    }
  }

  fn extract_all_with_password(
    &mut self,
    directory: String,
    overwrite: bool,
    password: String,
  ) -> Result<(), ArchiveError>{
    let directory = PathBuf::from(directory);
    let file_numbers: Vec<_> = (0..self.len()).collect();
    let plans = self.prepare_extraction(&file_numbers, &directory, overwrite, true)?;
    if plans.iter().any(|plan| plan.is_symlink) {
      return Err(ArchiveError::InvalidEntryName);
    }
    if password.is_empty() && plans.iter().any(|plan| plan.is_encrypted) {
      return Err(ArchiveError::PasswordRequired);
    }
    extract_plans_sequential(
      &mut self.z_archive,
      &directory,
      plans,
      overwrite,
      Some(password.as_str()),
    )
  }
}

#[cfg(test)]
mod tests {
  use std::fs;
  use std::io::Write;
  use std::path::PathBuf;
  use std::sync::atomic::{AtomicU64, Ordering};

  use zip::write::SimpleFileOptions;
  use zip::CompressionMethod;

  use super::*;

  static TEST_DIRECTORY_SEQUENCE: AtomicU64 = AtomicU64::new(0);

  struct TestDirectory(PathBuf);

  impl TestDirectory {
    fn new(name: &str) -> Self {
      let sequence = TEST_DIRECTORY_SEQUENCE.fetch_add(1, Ordering::Relaxed);
      let path = std::env::temp_dir().join(format!(
        "nikki-albums-memory-zip-{name}-{}-{sequence}",
        std::process::id()
      ));
      fs::create_dir_all(&path).unwrap();
      Self(path)
    }
  }

  impl Drop for TestDirectory {
    fn drop(&mut self) {
      let _ = fs::remove_dir_all(&self.0);
    }
  }

  fn test_archive_bytes(entries: &[(&str, &[u8])]) -> Vec<u8> {
    let mut writer = zip::ZipWriter::new(Cursor::new(Vec::new()));
    let options = SimpleFileOptions::default().compression_method(CompressionMethod::Stored);
    for (name, contents) in entries {
      writer.start_file(*name, options).unwrap();
      writer.write_all(contents).unwrap();
    }
    writer.finish().unwrap().into_inner()
  }

  #[test]
  fn reads_exports_and_extracts_in_memory_archives() -> Result<(), ArchiveError> {
    let bytes = test_archive_bytes(&[("folder/hello.txt", b"hello"), ("root.bin", &[0, 1, 2, 3])]);
    let original = bytes.clone();
    let mut archive = MemoryZipArchive::from_bytes(bytes)?;

    assert_eq!(archive.len(), 2);
    assert_eq!(
      archive.filenames(),
      ["folder/hello.txt".to_owned(), "root.bin".to_owned()]
    );
    assert_eq!(
      archive.read_string_by_name("folder/hello.txt".to_owned())?,
      "hello"
    );
    assert!(archive.stat_by_name("root.bin".to_owned())?.is_file);
    assert_eq!(archive.to_bytes(), original);

    let directory = TestDirectory::new("extract");
    archive.extract_all(directory.0.to_string_lossy().into(), false)?;
    assert_eq!(fs::read(directory.0.join("folder/hello.txt"))?, b"hello");
    assert_eq!(fs::read(directory.0.join("root.bin"))?, [0, 1, 2, 3]);
    assert_eq!(archive.into_bytes(), original);
    Ok(())
  }

  #[test]
  fn creates_a_valid_empty_in_memory_archive() -> Result<(), ArchiveError> {
    let mut archive = MemoryZipArchive::new()?;

    assert!(archive.is_empty());
    assert!(archive.entries()?.is_empty());

    let reopened = MemoryZipArchive::from_bytes(archive.into_bytes())?;
    assert!(reopened.is_empty());
    Ok(())
  }
}
