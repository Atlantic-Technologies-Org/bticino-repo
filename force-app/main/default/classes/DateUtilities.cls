/*
 * Metodo per la gestione delle Date
 */
public class DateUtilities {

  // ritorna una data a partire dalla stringa di input
  // il formato della data deve essere:
  // [G]G/[M]M/AAAA
  // esempio: 2/7/2009 o 02/07/2009 
  public static Date getDate(String str_date) {
    String[] vector_date = str_date.split('/');
    return date.newInstance( Integer.valueOf(vector_date[2]),  // YEAR
                             Integer.valueOf(vector_date[1]),  // MONTH
                             Integer.valueOf(vector_date[0]) ); // DAY    
  }

  // dato il parametro stringa rappresentante la data nel formato
  // GG[sep]MM[sep]AAAA
  // con sep il carattere separatore arbitrario (facoltativo)
  // ritorna la stringa nel formato AAAAMMGG
  // esempi: 02/07/2009 -> 20090702
  //         02072009 -> 20090702
  public static String getDateCode(String str_date) {
    if (str_date.substring(2,3) <= '9' && str_date.substring(2,3) >= '0') {
        
        // str_date è del formato GGMMAAAA
        // ritorna AAAAMMGG
      return str_date.substring( str_date.length() - 4 )
             + str_date.substring( 2, 4 )
             + str_date.substring( 0, 2 );
              
    } else {
        
        // str_date è del formato GG(sep)MM(sep)AAAA
      // ritorna AAAAMMGG
      return str_date.substring( str_date.length() - 4 )
             + str_date.substring( 3, 5 )
             + str_date.substring( 0, 2 );
    }
  }

  // Ritorna la stringa nel formato EU: [G]G(sep)[M]M(sep)AAAA
  // a partire dal parametro d e dal carattere separatore sep
  public static String convertToEUFormat (Date d, String sep) {
    Integer day = d.day(), 
            month = d.month(),
            year = d.year();
            
    return day + sep + month + sep + year;
  }
}