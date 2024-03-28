/* 
 * Metodi per la gestione dei Numeri
 */
public class DecimalUtilities {
 
 // Converte in numero la stringa presente
 // alla posizione index dell'array vector
 // se ci sono problemi di conversione (eccezioni)
 // ritorna il valore old_value
 public static Decimal getFromVector(String[] vector, Integer index, Decimal old_value) {
    
    // se index è fuori range ritorno il valore old_value
    if (index < vector.size()) {
        
        // hacking per la gestione dell'ultimo carattere
        // se il numero si trova alla fine della riga di un file
        // viene anche inserito il carattere \r alla fine della stringa
      Integer last_index = vector[index].length() - 1;
      String last_char = vector[index].substring(last_index );
      
      // se l'ultimo carattere non è una cifra 
      // non considero l'ultimo carattere
      if (last_char < '0' || last_char > '9') {
        
        
            // converto il numero sostituente la virgola con il punto
            // per effettuare correttamente la conversione
          return Decimal.valueOf(vector[index].substring(0, last_index).replaceFirst(',','.'));
        
          
      } else {
        
        
            // converto il numero sostituente la virgola con il punto
          // per effettuare correttamente la conversione
          return Decimal.valueOf(vector[index].replaceFirst(',','.'));
        
        
      }            
    } else {
      return old_value;
    }
  }
 
}