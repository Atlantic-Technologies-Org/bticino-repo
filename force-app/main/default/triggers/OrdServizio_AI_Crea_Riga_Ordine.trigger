/* Trigger che inserisce la riga d'ordine corrispondente all'inserimento del servizio padre
 * recuperando la Descrizione di quel Prodotto 'speciale' ed il Prezzo di Listino (se esistente)
*/
trigger OrdServizio_AI_Crea_Riga_Ordine on Z_OrdineServizio__c (after insert) {

    if (!TriggerUtilities.isDisableForUser()) 
    {
        Z_OrdineServizio__c os = Trigger.new[0];
        System.debug('*********DENTRO AL TRIGGER CHE INSERISCE LA RIGA ORDINE**********Trigger.new[0]: '+Trigger.new[0]);
        Z_RigaOrdineServizio__c ros = new Z_RigaOrdineServizio__c();       
        ros.Z_Ordine_di_servizio__c = os.Id;
        System.debug('*********DENTRO AL TRIGGER CHE INSERISCE LA RIGA ORDINE**********ros.Z_Ordine_di_servizio__c: '+ros.Z_Ordine_di_servizio__c);
        ros.Z_Prodotto__c 			= os.Z_Servizio__c; // null in casi 'ART_BT_BO'
        System.debug('*********DENTRO AL TRIGGER CHE INSERISCE LA RIGA ORDINE**********ros.Z_Prodotto__c: '+ros.Z_Prodotto__c);
        // Distinguo in base al TIPO SERVIZIO
        String artRiga;
        if(os.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_ASSONSITEFG) { 
            // L'Articolo sulla riga è quello speciale del servizio e non ha listino 
            artRiga = 'ART_SPEC';         
        } else if(os.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_SOSTFG) {
            // L'Articolo sulla riga lo cerca il BO tra quelli con prezzo a listino
            artRiga = 'ART_BT_BO';
        } else if(os.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_VISMANPREV) {
            // L'Articolo del Servizio è anche quello sulla riga ed ha prezzo a listino
            artRiga = 'ART_BT';
        } else if(os.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_ASSTECN) {
            // L'Articolo sulla riga è quello speciale del servizio e non ha listino 
            artRiga = 'ART_SPEC';
        } else if(os.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_MESINFUNZ) {
            // L'Articolo del Servizio è anche quello sulla riga ed ha prezzo a listino
            artRiga = 'ART_BT';
        } else if(os.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_RIPARAZ) {
            // L'Articolo sulla riga è quello speciale del servizio e non ha listino 
            artRiga = 'ART_SPEC';
        } else if(os.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_INTVERTECN) {
            // L'Articolo sulla riga è quello speciale del servizio e non ha listino 
            artRiga = 'ART_SPEC';
        } else if(os.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_EXC) {
            // L'Articolo sulla riga lo cerca il BO tra quelli con prezzo a listino
            artRiga = 'ART_BT_BO';
        }

        // Se ODS da E-Commerce per ora è un 'MH - Intervento CAT' e il WS imposta articolo=servizio e prezzi di listino e di vendita
        
        // Qui recupero il prezzo di Listino la descrizione per l'articolo sulla riga
        if(os.Z_Provenienza__c == Cost.ASSET_ORIGINE_eCOMM) {
            //Product2 prd = [Select Name, Z_Gruppo__r.Name From Product2 Where Id = :os.Z_Servizio__c];
            //ros.Z_Desc_Prodotto__c = prd.Z_Gruppo__r.Name +' - '+ prd.Name;
        } 
        else 
        {

            if(artRiga == 'ART_BT' || artRiga == 'ART_SPEC') {

                // Inserisco la descrizione per l'articolo (anche se poi non la faccio vedere)
                Product2 prd = [Select Name, Z_Gruppo__r.Name From Product2 Where Id = :os.Z_Servizio__c];
                ros.Z_Desc_Prodotto__c = prd.Z_Gruppo__r.Name +' - '+ prd.Name;
    
                // Recupero (se esistente) il prezzo di listino RR per l'articolo
                String tipoListino = Cost.LISTINO_RR + '%';
                List<Z_Listino__c> lListino = [SELECT Id, Name, Z_Listino__c, Z_Stato__c FROM Z_Listino__c 
                                               WHERE Name LIKE :tipoListino and Z_Stato__c = 'Attivo'];
                if(!lListino.isEmpty()) {
                    for(Z_Listino__c l : lListino) {
                        List<PricebookEntry> lprezzo = [SELECT Product2Id, ProductCode, UnitPrice, Pricebook2Id FROM PricebookEntry 
                                                        Where Pricebook2Id = :l.Z_Listino__c and Product2Id = :os.Z_Servizio__c];                
                        if(!lprezzo.isEmpty()) {
                            for(PricebookEntry pbe : lprezzo)
                                ros.Z_Prezzo_di_Listino__c = pbe.UnitPrice;   // Dovrebbe essercene solo 1
                        } else 
                            ros.Z_Prezzo_di_Listino__c = 0;
                    }
                }                          
            
                if(artRiga == 'ART_BT') {
                    // Riporto il prezzo di listino su quello di Vendita, che poi sarà sempre modificabile
                    ros.Z_Importo__c = ros.Z_Prezzo_di_Listino__c;
                }    
            }
        }
        
        // *** INSERISCO SEMPRE LA RIGA ***                                    
        /*try {*/
            insert ros;
        	System.debug('*********DENTRO AL TRIGGER CHE INSERISCE LA RIGA ORDINE**********ros.Z_Ordine_di_servizio__c: '+ros.Z_Ordine_di_servizio__c);
        /*} 
        catch (Exception e) 
        {               
            ros.addError( 'ATTENZIONE: errore in inserimento Riga Ordine di Servizio - '+e);            
        }*/
    }

}