/*
 * Mappa estesa - permette l'inserimento
 * di un numero di elementi maggiore
 * del limite imposto da SFDC, teoricamente infinito
 * funziona solo per le Stringhe
 */
public class ExtendedMap {
    
    // limite massimo numero elementi imposto da SFDC 
    public static Integer MAP_LIMIT = 1000;
    
  // gestisco la mappa estesa
  // con una mappa standard e un reference
  // a un'altra mappa estesa
  // in pratica una lista concatenata di mappe estese
  private Map<String, String > instance_map;
  private ExtendedMap next_extended_map;
  
  // Costruttore
  public ExtendedMap() {
    // inizializzo le mappe
    this.instance_map = new Map<String, String>();
    this.next_extended_map = null;
  }
  
  // inserisco una nuova
  // coppia (chiave,valore)
  // nella mappa estesa
  public void put(String key, String value) {
    // se la chiave esiste nella mappa o la mappa non è piena inserisco 
    if (this.instance_map.containsKey(key) || this.instance_map.size() < MAP_LIMIT) {
      this.instance_map.put(key, value);
    } else {
        // se la mappa è piena inserisco nella
        // mappa estesa successiva
      if (this.next_extended_map == null) next_extended_map = new ExtendedMap();
      this.next_extended_map.put(key, value);
    }
  }
  
  // ritorna il valore data la chiave
  public String get(String key) {
    // cerco la chiave nella mappa
    String ret_id = this.instance_map.get(key);
    
    // se non trovo la chiave cerco nella
    // successiva mappa estesa
    // se inizializzata
    if (ret_id == null && this.next_extended_map != null) {
      return this.next_extended_map.get(ret_id);
    } else {
      return ret_id;
    }
  }

}