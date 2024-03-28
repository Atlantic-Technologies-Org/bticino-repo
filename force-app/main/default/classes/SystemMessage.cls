/**
 * Messaggi di Sistema
 */
global class SystemMessage {

  // Messaggio di errore da visualizzare
  // all'avvenimento di un'eccezione e
  public static String getErrorString(String className, Exception e)  {
    return 'Si è verificato un errore in '
           + className
           + '. Se dovesse ripetersi, copiare il testo seguente e contattare l\'amministratore. '
           + e;
  }
  
  // Messaggio di errore da visuallizzare
  // all'avvenimento di un'eccezione e
  // all'interno di un controller className
  public static PageReference controllerError(String className, Exception e){
    System.debug('$$$ BIC - ERRORE: '+ SystemMessage.getErrorString(className, e));

    ApexPages.addMessage( new ApexPages.Message( ApexPages.Severity.ERROR,
                                                 SystemMessage.getErrorString(className, e)
                                               )
                        );
    return null;
  }
  
  // Messaggio di errore da visualizzare 
  // all'interno di una pagina visualforce
  public static PageReference messageError(String s){
    System.debug('$$$ BIC - ERRORE: '+s);
        
    ApexPages.addMessage( new ApexPages.Message(ApexPages.Severity.ERROR, s) );
    return null;
  }
  
  // Messaggio di warning da visualizzare 
  // all'interno di una pagina visualforce
  public static PageReference messageWarning(String s){
    System.debug('$$$ BIC - ERRORE: '+s);
        
    ApexPages.addMessage( new ApexPages.Message(ApexPages.Severity.WARNING, s) );
    return null;
  }
    
  // Messaggio di info da visualizzare 
  // all'interno di una pagina visualforce
  public static PageReference messageInfo(String s){
    System.debug('$$$ BIC - INFO: '+s);
        
    ApexPages.addMessage( new ApexPages.Message(ApexPages.Severity.INFO, s) );
    return null;
  }
  
  // Messaggio di info con i dettagli da
  // visualizzare all'interno
  // di una pagina visualforce  
  public static PageReference messageInfo(String s, String detail) {
    System.debug('$$$ BIC - INFO: '+s + ' - ' + detail);
        
    ApexPages.addMessage( new ApexPages.Message(ApexPages.Severity.INFO, s, detail) );
    return null;
  }
  
  public static PageReference messageConfirm(String s){
    System.debug('$$$ BIC - CONFIRM: '+s);
        
    ApexPages.addMessage( new ApexPages.Message(ApexPages.Severity.CONFIRM, s) );
    return null;
  }
  
  public static void clearMessages(){
        for(ApexPages.Message m: ApexPages.getMessages())
        	m = null;
  }
  
  // ritorna il messaggio dell'eccezione
  public static String getWellFormedMessage(Exception e){
  	
  	if(e instanceof DMLException || e instanceof EmailException){
  		
	    System.StatusCode stausCodeVal = e.getDmlType(0);
	    
	    // se lo stato è FIELD_CUSTOM_VALIDATION_EXCEPTION
	    // ritorna solo la prima del messaggio precedente
	    // alla prima virgola presente nel messaggio
	    if (stausCodeVal == StatusCode.FIELD_CUSTOM_VALIDATION_EXCEPTION)
	    	return e.getMessage().split(',', 2).get(1);
	    else
	    	if(stausCodeVal == StatusCode.INSUFFICIENT_ACCESS_OR_READONLY)
	    		return 'Privilegi non sufficienti ad eseguire l\'operazione';
	    else
	    	if(stausCodeVal == StatusCode.NO_APPLICABLE_PROCESS)
	    		return 'Criteri non validi per inoltrare la richiesta. '+
	    				'Se si ritiene che non sia corretto, contattare l\'amministratore del sistema.';
	    else
	    	if(stausCodeVal == StatusCode.ALREADY_IN_PROCESS)
	    		return 'Attendere l\'esito della richiesta in corso prima di inoltrare un\'ulteriore richiesta.';
	    else
	    	if(stausCodeVal == StatusCode.DUPLICATE_VALUE)
	    		return 'Riscontrato valore duplicato: riprovare ad eseguire l\'operazione';
	    else
	    	return e.getMessage();
	           
  	}else
		return e.getMessage();
  }
  
  // ritorna il messaggio di errore
  // legato a un'operazione sul Database  
  public static String getWellFormedMessage(Database.Error err){
    // se lo stato è FIELD_CUSTOM_VALIDATION_EXCEPTION
    // ritorna solo la prima del messaggio precedente
    // alla prima virgola presente nel messaggio
    if (err.getStatusCode() == StatusCode.FIELD_CUSTOM_VALIDATION_EXCEPTION)
      if(err.getMessage().split(',', 2).size()>1)
      	return err.getMessage().split(',', 2).get(1);
      else
      	return err.getMessage().split(',', 2).get(0);
    else 
      return err.getMessage();
  }
  
  // Messaggio di errore da visualizzare all'interno di una pagina visualforce
  public static void messageError(Exception e){
    System.debug('$$$ BIC - ERRORE: '+e);
        
    ApexPages.addMessages(e);
  }
}