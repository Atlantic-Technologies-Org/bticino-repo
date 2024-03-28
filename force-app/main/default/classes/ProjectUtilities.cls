/*
 * Classe a supporto delle operazioni sui progetti
 */

global class ProjectUtilities
{
    // variabile statica usata per gestire l'inserimento dei vari ...
    // ... oggetti alla creazione di un nuovo progetto
    public static boolean createFromProject = false;

    /*
     *   NotificaTeamAzione è il webservice che notifica via mail la creazione o la modifica di un progetto ...
     *   ... ai componenti del Team Azione, a seguito del click da parte di un utente sul pulsante "Notifica Team Azione" 
     *
     *   @param Z_Progetto__c p: il progetto creato o modificato
     *   @return Boolean: true se l'invio è corretto di tutte le e-mail è andato a buon fine; false altrimenti
     */
    public static webservice Boolean NotificaTeamAzione(Z_Progetto__c p, List<ID> sel)
    {
        if (p.Id != null && p.Name != null)
        {
            // Seleziono gli indirizzi mail dei destinatari
            String[] targetEmails = new List<String>();
            
            for (Z_Team_Azione__c ta : [select Z_Utente__r.Email from Z_Team_Azione__c where Z_Progetto__c = :p.Id AND Id IN :sel AND Z_Utente__c <> :UserInfo.getUserId()])
                targetEmails.add(ta.Z_Utente__r.Email);
            
system.debug('targetEmails.size(): ' + targetEmails.size());
            if (targetEmails.size() > 0)
            {
                //11/02/2010:Aborsani: aggiunta email dell'utente che preme il bottone di notifica
                targetEmails.add([Select Email From User where id = :UserInfo.getUserId() limit 1].email);
                
                // Creo il messaggio da inviare
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();

                mail.setToAddresses(targetEmails);
                mail.setSenderDisplayName(Userinfo.getName());
                mail.setSubject('BIC - Opportunità - Notifica creazione/modifica opportunità "' + p.Name + '"');
                mail.setHtmlBody('<p style="font-family: Verdana"> L\'opportunità "<span style = "font-weight: bold">' + p.Name + '</span>" è stato creato/modificato in data ' + DateUtilities.convertToEUFormat(Date.today(),'/') + ' e fai parte del suo Team Azione.<br><br><span style="font-family:Verdana; position:relative; top:2em"><a href="https://emea.salesforce.com/' + p.Id + '">Clicca qui per accedere al progetto modificato</a></span>');
                //mail.setHtmlBody('<p style="font-family: Verdana"> L\'opportunità "<span style = "font-weight: bold">' + p.Name + '</span>" è stato creato/modificato in data ' + DateUtilities.convertToEUFormat(Date.today(),'/') + ' e fai parte del suo Team Azione.<br><br><span style="font-family:Verdana; position:relative; top:2em"><a href="https://test.salesforce.com/' + p.Id + '">Clicca qui per accedere al progetto modificato</a></span>');
                mail.setUseSignature(false);
                mail.setSaveAsActivity(false);

                // Invio il messaggio
                List<Messaging.SendEmailResult> sers = Messaging.sendEmail(new Messaging.SingleEmailMessage[] {mail});

                // L'invio di ogni singola mail potrebbe non essere andato a buon fine ...
                // ... inficiando l'intero invio non avendo permesso successi parziali (manca il secondo parametro di sendEmail)
                Boolean success = true;

                for (Messaging.SendEmailResult ser : sers)
                {
                    if (!ser.isSuccess())
                    {
                        success = false;
                        break;
                    }
                }
    
                // Se gli invii sono andati tutti a buon fine, ritorno true, altrimenti false
                if (success)
                    return true;
                else
                    return false;
            }
            else
                return false;
        }
        else
            return false;
    }

    /*
     *   NotificaOpportunit è il webservice che notifica via mail la creazione di una trattativa al suo titolare ...
     *   ... (venditore associato ad un cliente coinvolto come IQ AGGIUDICATARIO) a seguito del click da parte di un utente sul pulsante "Crea Trattative" 
     *
     *   @param Opportunity t: la trattativa creata
     *   @return Boolean: true se l'invio è corretto di tutte le e-mail è andato a buon fine; false altrimenti
     */
    public static Boolean NotificaOpportunit(Opportunity t)
    {
system.debug('ALB - ID: '+t.Id+' - NAME: '+t.Name+' - PROG: '+t.Z_IdProg__c+' - OWNER: '+t.OwnerId );   
        if (t.Id != null && t.Name != null && t.Z_IdProg__c != null && t.OwnerId != null)
        {
            // Creo il messaggio da inviare
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();

            mail.setTargetObjectId(t.OwnerId);
            //mail.setTargetObjectId(UserInfo.getUserId());
            mail.setSenderDisplayName(Userinfo.getName());
            mail.setSubject('BIC - Progetti - Notifica creazione trattativa "' + t.Name + '"');
            mail.setHtmlBody('<p style="font-family: Verdana"> La trattativa "<span style = "font-weight: bold">' + t.Name + '</span>" è stata creata in data ' + DateUtilities.convertToEUFormat(Date.today(),'/') + '.<br>Lei è il titolare dell\'oggetto in questione.<br><br><span style="font-family:Verdana; position:relative; top:2em"><a href="https://cs2.salesforce.com/' + t.Id + '">Clicca qui per accedere alla trattativa creata</a></span><br><span style="font-family:Verdana; position:relative; top:2em"><a href="https://emea.salesforce.com/' + t.Z_IdProg__c + '">Clicca qui per accedere al progetto</a></span>');
            //mail.setHtmlBody('<p style="font-family: Verdana"> La trattativa "<span style = "font-weight: bold">' + t.Name + '</span>" è stata creata in data ' + DateUtilities.convertToEUFormat(Date.today(),'/') + '.<br>Lei è il titolare dell\'oggetto in questione.<br><br><span style="font-family:Verdana; position:relative; top:2em"><a href="https://cs2.salesforce.com/' + t.Id + '">Clicca qui per accedere alla trattativa creata</a></span><br><span style="font-family:Verdana; position:relative; top:2em"><a href="https://test.salesforce.com/' + t.Z_IdProg__c + '">Clicca qui per accedere al progetto</a></span>');
            mail.setUseSignature(false);
            mail.setSaveAsActivity(false);

            // Invio il messaggio
            List<Messaging.SendEmailResult> sers = Messaging.sendEmail(new Messaging.SingleEmailMessage[] {mail});

            // L'invio di ogni singola mail potrebbe non essere andato a buon fine ...
            // ... inficiando l'intero invio non avendo permesso successi parziali (manca il secondo parametro di sendEmail)
            Boolean success = true;

            for (Messaging.SendEmailResult ser : sers)
            {
                if (!ser.isSuccess())
                {
                    success = false;
                    break;
                }
            }

            // Se gli invii sono andati tutti a buon fine, ritorno true, altrimenti false
            if (success)
                return true;
            else
                return false;
        }
        else
            return false;
    }
    
    // 04.04.2012 - AlbertoF: 
    // Metodo che in SOSPENSIONE di un Progetto verifica che la Data di Sospensione non sia successiva a quella di Chiusura Prevista
    // 23/08/2016 BobH2o : Inserendo la data di sospensione anche per il Cantiere che non 
    // prevede la definizione della data di prevista chiusura
    // si rende necessario evitare il controllo per il tipo opportunità cantiere.
    // Inserita Sospensione anche 
    // 21/09/2016 RDellAcqua: modifica per abilitare la sospsensione anche per il cantiere
    // ma solo per quelli presenti nel TA
    
    public static webservice String VerificaDataSospensioneProgetto(Id idPrg) {
        String retVal;
        Z_Progetto__c prg = [select id, Z_Sospesa_Fino_a__c, 
        							Z_Chiusura_Prevista_Progetto__c,
        							Z_Tipo_di_Opportunita__c
        					   from Z_Progetto__c Where Id = :idPrg];
        // 21/09/2016: Modifica per gestione sospensione da parte degli appartenenti al team					      					   
        //if (prg.Z_Tipo_di_Opportunita__c != Util_LavoroCantiere.TIPO_OPPORTUNITA_CANTIERE ) {
        if ( !Util_LavoroCantiere.CheckTeamAzione (idPrg, UserInfo.GetUserId() )) {
	        if(prg.Z_Chiusura_Prevista_Progetto__c == null &&
	           prg.Z_Tipo_di_Opportunita__c != Util_LavoroCantiere.TIPO_OPPORTUNITA_CANTIERE )
	            retVal = 'ATTENZIONE: la data di "Chiusura Prevista" deve essere specificata!';
	            
	        if(prg.Z_Sospesa_Fino_a__c > prg.Z_Chiusura_Prevista_Progetto__c) 
	        	retVal = 'ATTENZIONE: la data "Sospesa fino a" non può essere successiva alla data di "Chiusura Prevista" del Progetto';
	    }
        return retVal;    
    }
    
    //27/04/2016:ABorsani:aggiunta variabile
    public static String sobjName = Z_Progetto__c.getSobjectType().getDescribe().getName();
    public static String RtCantieri = 'Z_Cantiere';
    
    public static RecordType rtCantiere{
    	
    	get{ if(rtCantiere==null)
    			rtCantiere= Util.retrieveRecordType(RtCantieri, sobjName);
    		return rtCantiere;
    	}
    	set;
    }
    
    public static String fonteBando = 'Bando';
    public static String fonteNess 	= 'Nessuna Fonte';
    public static String fonteFTC 	= 'Segnalazione FTC';
    public static String tipoProgettoCant = 'Cantiere';
    public static String statusAperta = 'Aperta';
    public static String tipoDimensione = 'Numero Appartamenti';
    
    //Raggruppa i progetti tramite una chiave
	public static void groupMapProj(Map<Id, List<Z_Progetto__c>> mapKeyProj, Z_Progetto__c proj, String key){
		
		if(!mapKeyProj.containsKey(key))
			mapKeyProj.put(key, new List<Z_Progetto__c>{proj});
		else
			mapKeyProj.get(key).add(proj);
	}
	
	//Raggruppa i progetti tramite una chiave
	public static void groupMapProj(Map<String, List<Z_Progetto__c>> mapKeyProj, Z_Progetto__c proj, String key){
		
		key = (String.isNotBlank(key)? key.toLowerCase(): null);
		
		if(!mapKeyProj.containsKey(key))
			mapKeyProj.put(key, new List<Z_Progetto__c>{proj});
		else
			mapKeyProj.get(key).add(proj);
	}
    
    //03/05/2016:ABorsani:generazione team azione
    public static Z_Team_Azione__c generaTeamAzione(Id prgId, Id usId, String ruolo){
    	
    	return new Z_Team_Azione__c(Z_Progetto__c 			= prgId,
				             		Z_Utente__c				= usId,
				             		Z_Ruolo_Venditore__c 	= ruolo);
    }
    
}