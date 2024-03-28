/* 
 * lista estesa per le stringhe
 * ExtendedList funziona per sObject generici
 * dato che SFDC considera il tipo String seperatamente
 * è necessario implementare
 * l'ExtendedList specifica per le Stringhe
 */
public class ExtendedStringList {
  
  // limite SFDC sul
  // numero masimo di
  // elementi in una lista 
  public static Integer LIST_LIMIT = 1000;
  
  // gestisco la lista estesa
  // con una lista di liste
  private List< List<String> > instance_list;
  // lista corrente nell'iterazione
  // della lista di liste
  private List< String > current_list;
  
  // iteratori usati nella
  // visita della lista di liste
  private Integer outer_iterator;
  private Integer inner_iterator;
  
  // reference alla successiva lista estesa
  // in pratica è una lista concatenata
  // di ExtendedStringList
  private ExtendedStringList next_extended_list;
  
  // costruttore standard
  // con lista vuota
  public ExtendedStringList() {
    this.instance_list = new List< List<String> >();
    this.current_list = null;
    this.outer_iterator = 0;
    this.inner_iterator = 0;
    this.next_extended_list = null;
  }
  
  // costruttore che carica nella lista
  // il contenuto di str_text separando
  // i vari elementi in str_separator
  public ExtendedStringList(String str_text, String str_separator) {
    // carico da str_text nella lista di liste
    this.instance_list = ExtendedStringList.loadFromString(str_text, str_separator);
    
    // se la lista non è vuota
    // impongo come lista corrente la prima delle
    // liste presenti in instance_list
    if (this.instance_list.size() > 0) {
      this.current_list = this.instance_list.get(0);
      this.outer_iterator = 1;
    } else {
      this.current_list = null;
      this.outer_iterator = 0;
    }
    
    this.inner_iterator = 0;
  }
    
  // ritorna la lista di liste di stringhe
  // a partire dal testo in str_text
  // dove i vari elementi sono separati dal
  // carattere str_separator
  private static List< List<String> > loadFromString(String str_text, String str_separator) {
    List<String > str_split, str_tmp;
    
    // lista risultante
    List< List<String> > result_list = new List< List<String> >();

    // visito il contenuto di str_text
    // fino a quando è presente un carattere
    // str_separator 
    while (str_text.indexOf(str_separator) != - 1) {
      // ritorno l'array degli elementi in str_text
      // separati da str_separator
      // ritorno al massimo LIST_LIMIT (1000) elementi
      str_split = str_text.split(str_separator, LIST_LIMIT);
      // l'ultimo elemento di str_split
      // potrebbe contenere altri
      // str_separator
      str_text = str_split.remove( str_split.size() - 1 );
      // ricavo altri 2 elementi
      // da str_text separati
      // da str_separator
      str_tmp = str_text.split(str_separator, 2);
      
      // inserisco il primo elemento di str_tmp in str_split
      str_split.add(str_tmp.remove(0));
      
      // aggiorno il testo
      // da analizzare
      if (str_tmp.size() > 0) {
        str_text = str_tmp.get(0);
      } else {
        str_text = '';
      }
      
      // aggiungo gli elementi
      // nella lista dei risultati
      result_list.add(str_split);
    }
    
    // se str_text non è vuota
    // lo inserisco come ultimo elemento
    // nella lista di liste ricavata
    if (str_text.length() > 0) result_list.add(new List<String>{ str_text });
    
    return result_list;
  }
    
  // ritorna true se sono presenti
  // altri elementi da visitare nella lista
  // si basa sugli iteratori
  public boolean hasNext() {
    // la lista non è stata visitata tutta
    // se l'iteratore più esterno non è arrivato
    // alla fine oppure se l'iteratore interno
    // non è arrivato alla fine della lista corrente
    // oppure se nella successiva lista estesa
    // ci sono ancora elementi da visitare
    return this.outer_iterator < this.instance_list.size()
           || ( this.current_list != null
                && this.inner_iterator < this.current_list.size() )
           || ( this.next_extended_list != null
                && this.next_extended_list.hasNext() );
  }
  
  // ritorna il prossimo elemento
  // della lista estesa
  // usa e aggiorna gli iteratori
  public String getNext() {
    // se l'iteratore interno non è alla
    // fine della lista corrente 
    // ritorno l'elemento puntato
    // da questo iteratore
    if ( this.inner_iterator < this.current_list.size() ) {
      return current_list.get( this.inner_iterator++ );
      
    } else if ( this.outer_iterator < this.instance_list.size() ) {
        // se l'iteratore esterno non è alla fine della lista
        // sposto in avanti l'iteratore esterno
        // e seleziono la nuova lista corrente
      this.current_list = this.instance_list.get( this.outer_iterator++ );
      this.inner_iterator = 0;
      // ritorno il primo elemento della lista corrente
      return this.current_list.get( this.inner_iterator++ );
      
    } else if (this.next_extended_list != null) {
        // se la successiva lista estesa non è nulla
        // richiamo lo stesso metodo per quella lista
      return this.next_extended_list.getNext();
      
    } else {
        // se non sono presenti elementi ritorna NULL
      return null;
    }
  }
  
  // ritorna true se sono
  // presenti almeno 2 elementi
  public Boolean hasMoreElements() {
    return this.current_list != null
           && this.current_list.size() > 1;
  }
  
  // rimuove l'elemento puntato
  // dagli iteratori
  public String removeCurrent() {
    // se la lista corrente non è nulla e
    // l'iteratore interno non è alla fine di tale lista
    // ritorna ed elimina dalla lista l'elemento
    // puntato da questo iteratore
    if ( this.current_list != null && this.inner_iterator < this.current_list.size()) {     
      return this.current_list.remove( this.inner_iterator );
      
    } else if ( this.next_extended_list != null ) {
        // se la lista successiva non è nulla
        // richiama lo stesso metodo
      return this.next_extended_list.removeCurrent();
      
    } else {        
        // se non è possibile rimuovere elementi
        // ritorna NULL
      return null;
    }
  }
  
  // resetto i valori iniziali 
  // degli iteratori
  public void reset() {
    this.inner_iterator = 0;
    
    // se la lista non è vuota
    if (this.instance_list.size() > 0) {
        // setto la lista corrente la prima della
        // lista di liste
      this.current_list = this.instance_list.get(0);
      // imposto l'iteratore esterno
      this.outer_iterator = 1;
      // resetto anche la successiva lista estesa
      // se presente
      if (this.next_extended_list != null) this.next_extended_list.reset();
      
    } else {        
        // se invece la lista è vuota
        // valorizzo l'iteratore esterno
        // e la lista corrente
      this.outer_iterator = 0;
      this.current_list = null;
    }
  }
  
  // ritorna il numero di elementi
  // della lista estesa
  public Integer size() {
    // se la lista è vuota ritorna 0
    if (this.instance_list == null) {
      return 0;
    } else {
        // la dimensione è calcolato così:
        // numero di liste di liste - 1 * LIST_LIMIT +
        // numero di elementi nell'ultima lista +
        // eventuali numero di elementi nella
        // successiva lista estesa
      return this.instance_list.get( this.instance_list.size() - 1).size()
             + this.instance_list.size() * LIST_LIMIT
             + (this.next_extended_list == null ? 0 : this.next_extended_list.size() );
    }
  }
  
  // aggiungo un elemento alla lista estesa
  public void add(String str) {
    // se la lista di liste è vuota
    if ( this.instance_list.size() == 0 ) {
        // aggiungo alla prima lista
        // della lista di liste
        // la stringa str
      this.instance_list.add( new List<String>() );
      this.instance_list[0].add(str);
      
    } else if ( this.instance_list.size() < LIST_LIMIT ) {
        // se la lista di liste non è piena
        // ricavo l'ultima lista della lista
        // di liste
      List<String> last = this.instance_list.get( this.instance_list.size() - 1 );
      
      // se questa ultima lista non è piena
      if (last.size() < LIST_LIMIT) {
        // aggiungo la stringa
        last.add(str);
      } else {
        // crea una nuova lista
        // con la stringa da inserire
        // e l'aggiungo alla lista
        // di liste
        List<String> new_last = new List<String>();
        new_last.add(str);
        this.instance_list.add(new_last);
      }
      
    } else {
        // se la lista di liste è piena
        // aggiungo l'elemento nella
        // successiva lista di liste
      if (this.next_extended_list == null) this.next_extended_list = new ExtendedStringList();
      this.next_extended_list.add( str );
    }
  }
  
  // ritorna la lista i-esima (base 0)
  // se l'indice è maggiore del numero di liste
  // ritorna una lista vuota
  public List<String> getList(Integer i) {
    if ( this.instance_list.size() > i) {
      return this.instance_list.get(i);
    } else {
      return new List<String>();
    }
  }
}