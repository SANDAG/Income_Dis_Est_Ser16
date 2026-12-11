library(DBI)
library(odbc)

# ACS Database -------------------------------------------------------------

connect_acs <- function() {
  
  con <- DBI::dbConnect(
    odbc::odbc(),
    Driver = "ODBC Driver 18 for SQL Server",
    Server = "PEFWSQL22",
    Database = "acs",
    Trusted_Connection = "Yes",
    Encrypt = "Yes",
    
    # Certificate trust workaround.
    # Remove when the certificate chain is fully trusted.
    TrustServerCertificate = "Yes"
  )
  
  if (!DBI::dbIsValid(con)) {
    stop("Failed to establish ACS database connection.")
  }
  
  con
}
