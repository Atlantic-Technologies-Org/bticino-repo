/* 
 * Lista estesa - permette di inserire 
 * infiniti elementi a livello teorico
 * il limite dell'Heap Size riduce
 * il numero massimo di elementi 
 */
public class ExtendedList {
    
    // limite attuale delle liste in SFDC  
  public static Integer LIST_LIMIT = 1000;
  
  // gestisco la lista estesa come una lista di liste standard  
  private List< List<sObject> > instance_list;
  
  // lista dummy che permette di effettuare le creazioni di nuove liste
  // dato che non è possibile fare in modo esplicito
  // new List< sObject >
  private List< sObject > dummy_list;
  
  // reference alla lista corrente in cui
  // eseguire l'inserimento
  private List< sObject > current_list;
  
  // iteratori usati per visitare la lista estesa
  private Integer outer_iterator;
  private Integer inner_iterator;
  
  // la lista di liste ha una capienza massima di 
  // 10000 elementi (1000 x 1000)
  // con questo reference è possibile concatenare 
  // più liste estese per non avere problemi
  // di dimensioni massime
  private ExtendedList next_extended_list;
    
  // Costruttore
  public ExtendedList(List< List<sObject> > dummy_list, List<sObject> inner_dummy_list) {
    
    // non è possibile fare new List<sObject>
    // uso il parametro dummy_list per eseguire
    // questa inizializzazione attraverso il clone
    this.instance_list= dummy_list.clone();
    this.instance_list.clear();
        
    // stesse considerazioni del punto precedente
    this.dummy_list = inner_dummy_list.clone();
    this.dummy_list.clear();
        
    // inizializzo i valori
    this.current_list = null;
    this.outer_iterator = 0;
    this.inner_iterator = 0;
    this.next_extended_list = null;
  }
    
  // aggiunge un nuovo elemento alla lista
  public void add(sObject obj) {
    
    // se la lista di liste è vuota
    // è necessario creare una nuova lista in cui
    // inserire il nuovo elemento
    if (this.instance_list.size() == 0) {
        
      this.instance_list.add( this.dummy_list.clone() );
      this.instance_list[0].add(obj);
      
    } else if (this.instance_list.size() < LIST_LIMIT) {
        // se la lista di liste non è oltre i limiti
        
        // ritorno l'ultima lista della lista di liste
        List<sObject> last = this.instance_list.get(this.instance_list.size() - 1);
        
      // se l'ultima lista non è piena inserisco
      // il nuovo elemento
      if (last.size() < LIST_LIMIT) {          
          last.add(obj);          
        } else {
            
            // se è piena creo una nuova lista
            // in cui inserisco il nuovo elemento
          List<sObject> new_last = last.clone();
          new_last.clear();
          new_last.add(obj);
          this.instance_list.add(new_last);         
        }
            
    } else {
          
          // se non c'è più spazio nella lista di liste
          // istanzio una nuova lista di liste e
          // aggiungo l'elemento in essa
          if (this.next_extended_list == null)
            this.next_extended_list = new ExtendedList(this.instance_list, this.dummy_list);            
      
      this.next_extended_list.add( obj );
    }
  }
    
  // aggiunge tutti gli elementi della lista
  public void addAll(List<sObject> list_obj) {
    
    // se la lista di liste è vuota
    // è necessario creare una nuova lista in cui
    // inserire gli elementi  
    if ( this.instance_list.size() == 0) {
        
      this.instance_list.add( this.dummy_list.clone() );
        this.instance_list[0].addAll(list_obj);
        
    } else if ( this.instance_list.size() < LIST_LIMIT) {
      // se la lista di liste non è oltre i limiti
      
      // ritorno l'ultima lista della lista di liste
      List<sObject> last = this.instance_list.get( this.instance_list.size() - 1 );
      
      // se l'ultima lista non è piena inserisco
      // i vari elementi
        if (last.size() + list_obj.size() <= LIST_LIMIT) {
          last.addAll( list_obj );  
        } else {
            
            // se è piena creo una nuova lista
        // in cui inserisco i vari elementi
            List<sObject> new_last = last.clone();
        new_last.clear();
        new_last.addAll(list_obj);
        this.instance_list.add(new_last);
        }
    } else {
        // se non c'è più spazio nella lista di liste
      // istanzio una nuova lista di liste e
      // aggiungo gli elementi in essa
      if (this.next_extended_list == null)
        this.next_extended_list = new ExtendedList(this.instance_list, this.dummy_list);
        
      this.next_extended_list.addAll(list_obj);
    }
  }
  
  // ritorna true se ci sono ancora 
  // degli elementi da visitare
  // nella lista
  // usa gli iteratori
  public boolean hasNext() {
    // la lista non è stata visitata tutta
    // se l'iteratore più esterno non è arrivato all'ultima lista
    // oppure se l'iteratore interno non è arrivato
    // all'ultimo elemento dell'ultima lista
    // oppure se si deve ancora finire
    // di visitare la lista estesa successiva
    return this.outer_iterator < this.instance_list.size()
           || ( this.current_list != null
                && this.inner_iterator < this.current_list.size() )
           || ( this.next_extended_list != null
                && this.next_extended_list.hasNext() );
  }
   
  // ritorna il prossimo elemento
  // della lista estesa
  // usa gli iteratori
  // ritorna NULL se non ci sono più elementi
  public sObject getNext() {
    // se l'iteratore interno non arrivato oltre l'ultima elemento
    // della lista corrente ritorna l'elemento puntato da questo
    // iteratore
    if ( this.inner_iterator < this.current_list.size() ) {
      return current_list.get( this.inner_iterator++ );
      
    } else if ( this.outer_iterator < this.instance_list.size() ) {
        // se l'iteratore esterno non è oltre l'ultima lista della lista
        // di lista ritorna il primo elemento della lista
      this.current_list = this.instance_list.get( this.outer_iterator++ );
      this.inner_iterator = 0;
      return this.current_list.get( this.inner_iterator++ );
      
    } else if (this.next_extended_list != null) {
        // se esiste una lista estesa successiva ritorna l'elemento
        // da questa lista estesa
      return this.next_extended_list.getNext();
      
    } else {
        // se non ci sono elementi da ritornare ritorna NULL
      return null;
    }
  }
      
  // Posizione gli iteratori all'inizio
  // della lista estesa
  public void reset() {
    this.inner_iterator = 0;
    
    // se la lista estesa non è vuota
    if (this.instance_list.size() > 0) {
        // la lista corrente diventa la prima
      this.current_list = this.instance_list.get(0);
      // l'iteratore esterno punta alla lista successiva alla prima
      this.outer_iterator = 1;
      // esegue il reset della eventuala lista succcessiva       
      if (this.next_extended_list != null) this.next_extended_list.reset();
    
    } else {
        // se non sono preventi elementi nella lista
        // la lista corrente è NULL
        // l'iteratore esterno è 0
      this.outer_iterator = 0;
      this.current_list = null;
    }
  }
  
  // esegui l'upsert degli oggetti presenti nella lista estesa
  // se per l'oggetto presente nella lista non è possibile
  // eseguire l'upsert scatta un'eccezione che non viene 
  // gestita.  
  public void doUpsert() {
    // upsert degli oggetti presenti nella lista
    for (List<sObject> l : this.instance_list) upsert l;
    
    // se è presente una lista successiva esegue l'upsert anche
    // degli oggetti presenti in questa lista
    if (this.next_extended_list != null) this.next_extended_list.doUpsert();
  }
    
  // Ritorna la lista numero index (a base 0)
  // della lista di liste
  // NON esegue il controllo se index è
  // dentro il range della lista
  public List<sObject> getList(Integer index) {
    return instance_list.get(index);
  }
  
  // Ritorna la lista di liste
  public Integer getSizeMainList() {
    return instance_list.size();
  }
}