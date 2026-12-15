// Add the necessary `Clone` implementations (and invocations)
//  to get the code to compile.

pub fn summary(ticket: Ticket) -> (Ticket, Summary) {
  (ticket.clone(), ticket.summary())
}

#[derive(Clone)]
pub struct Ticket {
  pub title: String,
  pub description: String,
  pub status: String,
}

impl Ticket {
  pub fn summary(self) -> Summary {
    Summary {
      title: self.title,
      status: self.status,
    }
  }
}

pub struct Summary {
  pub title: String,
  pub status: String,
}

#[cfg(test)]
mod tests {
  use super::*;

  #[test]
  fn summary_returns_a_summary() {
    let ticket = Ticket {
      title: "Bug in code".to_string(),
      description: "There is a bug in the code.".to_string(),
      status: "Open".to_string(),
    };

    let (ticket_clone, summary) = summary(ticket);

    assert_eq!(ticket_clone.title, "Bug in code");
    assert_eq!(ticket_clone.description, "There is a bug in the code.");
    assert_eq!(ticket_clone.status, "Open");

    assert_eq!(summary.title, "Bug in code");
    assert_eq!(summary.status, "Open");
  }
}
