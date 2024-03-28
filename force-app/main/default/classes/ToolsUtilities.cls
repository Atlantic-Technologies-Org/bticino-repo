/*
 * Classe contenente metodi statici
 * di diversa utilità
 */
public class ToolsUtilities {

  public static final String DEFAULT_SEP = '\n';
  public static final String EMPTY = '';
    
  // ritorna la lista ordinata dei nomi dei
  // trigger creati o modificati
  // dall'utente corrente  
  public static String[] getOwnTriggers() {
    return getTriggers( UserInfo.getUserId() );
  }
  
  // ritorna la lista dei nomi dei
  // trigger creati o modificati
  // dall'utente con Id = userID  
  public static String[] getTriggers(Id userId) {       
      String[] res = new String[] {};
      // inserisco i vari nomi dei trigger nell'array di ritorno
        for (ApexTrigger at : [ select Name
                                from ApexTrigger
                                where CreatedById = :userId
                                      or LastModifiedById = :userId
                                order by Name] ) res.add( at.Name );
        return res;
  }

  // stampa a debug la lista ordinata
  // separata dal carattere sep
  // dei nomi dei trigger creati o
  // modificati dall'utente corrente
  public static void debugOwnTriggers( String sep ) {
    debugArray( getOwnTriggers(), sep );
  }
  
  // stampa a debug la lista ordinata
  // separata da DEFAULT_SEP
  // dei nomi dei trigger creati o
  // modificati dall'utente corrente
  public static void debugOwnTriggers() {
    debugArray( getOwnTriggers(), DEFAULT_SEP );
  }

  // ritorna la lista degli elementi della
  // picklist passata come parametro fieldRes
  // esempio:  
  public static String[] getPickListValue(Schema.DescribeFieldResult fieldRes) {
    String[] res = new String[]{};
    // inserisco i vari elementi della picklist nell'array di ritorno
    for ( Schema.PicklistEntry pe : fieldRes.getPicklistValues() ) res.add( pe.getValue() );
    return res;
  }
  
  // stampa a debug la lista degli elementi
  // separata da DEFAULT_SEP della
  // picklist passata come parametro fieldRes
  // esempio: debugPickListValue( Account.Industry.getDescribe() );
  public static void debugPickListValue(Schema.DescribeFieldResult fieldRes ) {
    debugArray( getPickListValue( fieldRes ) );
  }
  
  // stampa a debug la lista degli elementi 
  // separata dal carattere sep della
  // picklist passata come parametro fieldRes
  // sep: separatore
  // esempio: debugPickListValue( Account.Industry.getDescribe(), ',' );
  public static void debugPickListValue(Schema.DescribeFieldResult fieldRes, String sep) {
    debugArray( getPickListValue( fieldRes ), DEFAULT_SEP );
  }
  
  // stampa a debug le stringhe nell'array arr
  // separati da DEFAULT_SEP
  public static void debugArray( String[] arr ) {
    debugArray( arr, DEFAULT_SEP );
  }
    
  // stampa a debug gli oggetti nell'array arr
  // separati da DEFAULT_SEP
  public static void debugArray( sObject[] arr ) {
    debugArray( arr, DEFAULT_SEP );
  }
    
  // stampa a debug le stringhe nell'array arr
  // separati da sep
  public static void debugArray( String[] arr, String sep ) {
    String text = EMPTY;
    for ( String val : arr ) text += val + sep;
    System.Debug( text );
  }
     
  // stampa a debug gli oggetti nell'array arr
  // separati da sep
  public static void debugArray( sObject[] arr, String sep ) {
    String text = EMPTY;
    for ( sObject val : arr ) text += val + sep;
    System.Debug( text );
  }

}