pub fn example() {
  // Trying to get the size of a str (or any other DST)
  // via `std::mem::size_of` will result in a compile-time error.

  // This fails to compile:
  //let _ = std::mem::size_of::<str>();

  // However, we can get the size of a reference to a str,
  // since references have a known size.
  let _ = std::mem::size_of::<&str>();
}

#[cfg(test)]
mod tests {
  use super::*;
  use std::mem::size_of;

  #[test]
  fn example_runs() {
    example();
  }

  #[test]
  fn string_slice_reference_has_a_known_size() {
    assert_eq!(size_of::<&str>(), 2 * size_of::<*const ()>());
  }
}
