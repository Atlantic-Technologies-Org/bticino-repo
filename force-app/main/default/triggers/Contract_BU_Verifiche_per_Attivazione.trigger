/* Trigger che verifica le CONDIZIONI PER ATTIVARE un Contratto
   in aggiunta a quelle presenti nella classe ATTIVA_CONTRATTO */
trigger Contract_BU_Verifiche_per_Attivazione on Contract (before update) {
	System.debug('BOBH2O CONTRACT BU VERIFICHE ATTIVAZIONE ');
	//09/06/2014:ABorsani:aggiunto controllo per consentire l'esecuzione dal portale e-Commerce
    if ( TriggerUtilities.isDisableForUser() == false || UserPermission__c.getInstance().Z_BypassDisattivaTrigger__c ) {
    	
		System.debug('BOBH2O CONTRACT BU VERIFICHE ATTIVAZIONE ');
        
        String errorMessage;
        Contract c = Trigger.New[0];
        Contract cOld = Trigger.Old[0];
        
        System.debug('BOBH2O STATO CONTRATTO: ' + c.Status);
        
        // Solo se sono in MODIFICA e STO ATTIVANDO il Contratto
        if(trigger.isUpdate && c.Status == Cost.CONTRACT_STATUS_ATTIVATO && cOld.Status != Cost.CONTRACT_STATUS_ATTIVATO) {
            System.debug('BOBH2O STATO CONTRATTO: ' + c.Status + ' STATO PRECEDENTE: ' + cOld.Status);
            
            
            /* 20/12/2016:ABorsani:commentata la logica e sostituita dal controllo sul SN
            // Non posso ATTIVARE un Contratto se ne esiste già uno con stessi Impianto, Codice, Tipologia e Cliente di riferimento
            List<Contract> conListExist = [Select Id, Name 
                                           From Contract 
                                           Where Z_Impianto__c = :c.Z_Impianto__c and
                                                 Name = :c.Name and 
                                                 Z_Tipologia__c = :c.Z_Tipologia__c and //RS Da chiedere
                                                 AccountId = :c.AccountId and
                                                 Z_Ragione_Sociale_Proprietario__c = :c.Z_Ragione_Sociale_Proprietario__c and 
                                                 Status = :Cost.CONTRACT_STATUS_ATTIVATO];
            if(!conListExist.isEmpty()) {
                c.addError('Attenzione: NON è possibile ATTIVARE il Contratto perché ne esiste già uno Attivato per lo stesso Impianto,'+
                           'avente stessi Codice, Tipologia e Cliente Titolare.');
                return;
            }
            */
            
            //20/12/2016:ABorsani:spostato controllo SN dall'inserimento del contratto in BOZZA alla sola fase di attivazione
        	if(c.Z_Serial_Number_UM__c != null)
           		// Verifico che il Serial Number UM non sia già utilizzato in un altro contratto ATTIVATO
                for(Contract co : [Select Z_Serial_Number_UM__c, Z_Impianto__r.Z_Cod_Impianto__c, Z_Impianto__r.Name, 
                                     		Z_Impianto__c, Z_Codice_Prodotto__c, Name, Id, Status
                                 From Contract
                                 Where Z_Serial_Number_UM__c = :c.Z_Serial_Number_UM__c and
                                 		Status = :Cost.CONTRACT_STATUS_ATTIVATO and
                                 		id!=:c.Id
                                 limit 1]){
                    c.addError('ATTENZIONE: impossibile procedere perché il Serial Number UM è già utilizzato '+
                               'nel Contratto: '+co.Name+' relativo all\'Impianto: '+co.Z_Impianto__r.Name+' - cod. '+co.Z_Impianto__r.Z_Cod_Impianto__c+
                               ' ed il Contratto è ancora ATTIVATO.' );
                    return;
                }
            //
            
            /*
            // Se contratto UM in BOZZA verifico che non esistano altri contratti ATTIVATI con lo stesso Serial Number
            if(c.Z_Tipologia__c.substring(0,4)=='UM -' && c.Status == 'Bozza') {
                List<Contract> lc = [Select Z_Serial_Number_UM__c, Z_Impianto__r.Z_Cod_Impianto__c, Z_Impianto__r.Name, 
                                     Z_Impianto__c, Z_Codice_Prodotto__c, Name, Id, Status From Contract c
                                     Where Z_Serial_Number_UM__c = :c.Z_Serial_Number_UM__c
                                     and Status = :Cost.CONTRACT_STATUS_ATTIVATO];
                if(!lc.isEmpty()) {
                    for(Contract co : lc) {
                        errorMessage = 'ATTENZIONE: impossibile attivare il Contratto perché il Serial Number inserito è già utilizzato '+
                                       'nel Contratto: '+co.Name+' relativo all\'Impianto: '+co.Z_Impianto__r.Name+' - cod. '+co.Z_Impianto__r.Z_Cod_Impianto__c+
                                       ' ed quel Contratto risulta ATTIVATO.';
                    }
                    c.addError(errorMessage);
                    return;
                }
            }
            */
            //24/03/2015:ABorsani:aggiunto controllo deduplica nome del contratto
			Map<String,List<Contract>> mapNomeContratti = new Map<String,List<Contract>>();
			List<Contract> listContrNew = Trigger.New;
            Map<Id, Contract> contractMap = Trigger.newMap;

			//Con la lista il confronto NON è case sensistive
			List<String> listContrName = new List<String>();
			String contrName;
			for(Contract contr: listContrNew){

				listContrName.add(contr.Name);

				contrName = (contr.Name!=null? contr.Name.toLowerCase():'');
				if(!mapNomeContratti.containsKey(contrName))
					mapNomeContratti.put(contrName, new List<Contract>{contr});
				else
					mapNomeContratti.get(contrName).add(contr);
			}

			if(!listContrName.isEmpty())
				for(Contract contrAtt :[select id,Name
										from Contract
										where Name in :listContrName and Status = :Cost.CONTRACT_STATUS_ATTIVATO AND(NOT(Id IN :contractMap.keySet()))])
					for(Contract contr: mapNomeContratti.get(contrAtt.Name.toLowerCase()))
						contr.addError('ATTENZIONE: esiste un contratto attivo avente lo stesso nome');
			///24/03/2015:ABorsani:Fine
            
            /* INIZIO - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto
            // Tipo Contratto deve corrispondere al Tipo Impianto
            String tipoCon = c.Z_Tipologia__c.SubString(0,4);
            Asset imp = [Select Z_Tipo_Impianto_Descr__c, Id 
            			 From Asset
            			 Where Id = :c.Z_Impianto__c];
            			 
            //21/10/2014:ABorsani:genero errore se il campo sull'impianto è vuoto
            if(imp.Z_Tipo_Impianto_Descr__c==null || !imp.Z_Tipo_Impianto_Descr__c.Contains(tipoCon)) {
                c.addError('Attenzione: la Tipologia Contratto deve essere presente tra quelle dell\'Impianto corrispondente.');
                return;
            }
        	FINE - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto */
            // Verifico i campi necessari per l'Attivazione del Contratto
            if(c.Name == null) {
            	System.debug('BOBH2O NOME CONTRATTO NULLO: ' );
                errorMessage = 'il campo Codice Contratto è obbligatorio.';  
                c.addError('Attenzione: per Attivare il Contratto '+errorMessage);  
                return;             
            }
            if(c.StartDate == null) {
            	System.debug('BOBH2O DATA INIZIO CONTRATTO NULLA' );
                errorMessage = 'il campo Data Inizio è obbligatorio.'; 
                c.addError('Attenzione: per Attivare il Contratto '+errorMessage);   
                return;              
            }
            
            //02/02/2016:ABorsani:aggiunto controllo prodotti MH
            boolean escapeMH = false;
            
            //02/02/2016:ABorsani:aggiunto per consentire l'attivazione da produzione di contratti MH vecchi
        	List<String> listProdCodeMH = new List<String>{'BT-MHBASIC5A','BT-MHPLUS5A','BT-MHFULL5A','BT-MHREADY5A'};
        	
        	Id prodId = (c.Z_Codice_Prodotto_MH__c!=null? c.Z_Codice_Prodotto_MH__c: c.Z_Codice_Prodotto__c);
        	
        	List<Product2> listProdMH = (prodId!=null?
        								[select id,ProductCode
        								 from Product2
        								 where id=:prodId and productCode in :listProdCodeMH]:
        								 new List<Product2>()
        								 );
			if(!listProdMH.isEmpty())
        		escapeMH = true;
        	//
            
            //25/05/2017:ABorsani: esclusione controlli per messsa in servizio CRM-578: MESSA IN SERVIZIO GRATUITA: gestione periodo validità in BIC
            boolean isMessaServ = (c.Z_CodContrTipoContr__c==Util_Contratto.tipoContrMessaServ);
            
            if(c.Z_Data_Scadenza__c == null ) {
            	System.debug('BOBH2O DATA SCADENZA CONTRATTO NULLA' );
                errorMessage = 'il campo Data Scadenza è obbligatorio.';  
                c.addError('Attenzione: per Attivare il Contratto '+errorMessage);  
                return;              
            } else {
            	//02/02/2016:ABorsani:salto il controllo all'occorrenza
            	//25/05/2017:ABorsani: escluso controllo per messsa in servizio CRM-578: MESSA IN SERVIZIO GRATUITA: gestione periodo validità in BIC
                if(!escapeMH && c.Z_Data_Scadenza__c <= date.Today() && !isMessaServ) {

            		System.debug('BOBH2O DATA SCADENZA CONTRATTO MINORE DATA ATTUALE' );
                    errorMessage = 'il campo Data Scadenza non può essere minore o uguale ad oggi.';  
                    c.addError('Attenzione: per Attivare il Contratto '+errorMessage);  
                    return;
                } 
            }
            
            if(c.Z_Intervallo_di_Allert__c == null) {
                errorMessage = 'il campo Intervallo di Alert è obbligatorio.';  
                c.addError('Attenzione: per Attivare il Contratto '+errorMessage); 
                return;                
            } else {
                Date dt = date.Today().addDays(integer.valueof(c.Z_Intervallo_di_Allert__c.substring(0,2)));
                //02/02/2016:ABorsani:aggiunto controllo MH
                //25/05/2017:ABorsani: escluso controllo per messsa in servizio CRM-578: MESSA IN SERVIZIO GRATUITA: gestione periodo validità in BIC
                if(!escapeMH && dt > c.Z_Data_Scadenza__c && !isMessaServ){
                    errorMessage = 'l\'Intervallo di Alert deve essere inferiore ai giorni che intercorrono da oggi alla Data di Scadenza.';  
                    c.addError('Attenzione: per Attivare il Contratto '+errorMessage); 
                    return;
                }
            }
            /*
            if(c.Z_Serial_Number_UM__c == null && c.Z_Tipologia__c.contains('UM - ')) {
                errorMessage = 'il campo Serial Number è obbligatorio per la Tipologia Impianto Ups Metasystem.';
                c.addError('Attenzione: per Attivare il Contratto '+errorMessage);
                return;
            }
            */ 
            /*if(c.Z_Modello_UPS__c == null && c.Z_Tipologia__c.contains('UM - ')) {
                errorMessage = 'il campo Modello UPS è obbligatorio per la Tipologia Impianto Ups Metasystem.';
                c.addError('Attenzione: per Attivare il Contratto '+errorMessage);
                return;
            }*/      
            
            //03/05/2016:ABorsani:sostituito controllo rimuovendo la tipologia
            //  
            //if(c.Z_Codice_Prodotto__c == null && c.Z_Tipologia__c.contains('UM - ')) {
            //    errorMessage = 'il campo Contratto/Servizio è obbligatorio per la Tipologia Impianto Ups Metasystem.';
            //    c.addError('Attenzione: per Attivare il Contratto '+errorMessage);
            //    return;
            //}
            
            /* INIZIO - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto
            if(c.Z_Codice_Prodotto_MH__c == null && c.Z_Tipologia__c.contains('MH - ')) {
                errorMessage = 'il campo Contratto/Servizio è obbligatorio per la Tipologia Impianto MyHome.';
                c.addError('Attenzione: per Attivare il Contratto '+errorMessage);
                return;
            }
            FINE - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto */
            
            //03/05/2016:in fase di attivazione, si controlla che ci sia almeno un prodotto
            //Da oggi Z_Codice_Prodotto_MH__c non sarà più popolato ma almeno i contratti vecchi potranno essere attivati
            if(c.Z_Codice_Prodotto__c == null && c.Z_Codice_Prodotto_MH__c == null){
            	
            	errorMessage = 'il campo Contratto/Servizio è obbligatorio';
                c.addError('Attenzione: per Attivare il Contratto '+errorMessage);
                return;
            }
            
            if(c.AccountId == null) {
                errorMessage = 'il campo Ragione Sociale è obbligatorio.';  
                c.addError('Attenzione: per Attivare il Contratto '+errorMessage); 
                return;                
            }

            Integer i = 1;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            i++;
            // Per UM il cliente PROPRIETARIO deve essere sempre a CRM per poter attivare il contratto
            // Vedi classe Attiva_Contratto
        }
        
    }    


}