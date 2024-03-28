/*
 * Controlla se esiste già un IMPIANTO basandosi sul campo codice normalizzato
 * Se non esiste consente l'inserimento/modifica aggiornando i campi di ricerca normalizzati
*/
trigger Asset_BI_BU_Deduplica on Asset (before insert, before update) {

    String origine;
    
    //if ( TriggerUtilities.isDisableForUser() == false ) {  // AFranzini:03.12.2013 - altrimenti il trigger non scatta con i WS per MyHome
    
        // Ricavo l'oggetto corrente e il precedente
        Asset a = Trigger.New[0];

        // Verifico se è stato creato un nuovo asset oppure se è stato modificato uno dei campi da 'normalizzare'
        if (Trigger.isInsert
            || a.AccountId != Trigger.Old[0].AccountId || a.Z_Cod_Impianto__c != Trigger.Old[0].Z_Cod_Impianto__c ||
               a.Name != Trigger.Old[0].Name || a.Z_Localita_Impianto__c != Trigger.Old[0].Z_Localita_Impianto__c ||
               a.Z_Cliente_Finale__c != Trigger.Old[0].Z_Cliente_Finale__c || 
               a.Z_Ragione_Sociale_Proprietario__c != Trigger.Old[0].Z_Ragione_Sociale_Proprietario__c ||
               a.Z_Cognome_Cliente_Finale__c != Trigger.Old[0].Z_Cognome_Cliente_Finale__c ||
               a.Z_Account_Norm__c == null || a.Z_Cliente_Finale_Normalizzato__c == null || 
               a.Z_Codice_Impianto_Normalizzato__c == null || a.Z_Localita_Impianto_Norm__c == null ||
               a.Z_Nome_Impianto_Norm__c == null || a.Z_Partita_Iva_Cli_Finale_Norm__c == null ||
               a.Z_Partita_Iva_Installatore_Norm__c == null) {
        
            // Normalizzo il Cliente Installatore e la sua P.Iva
            if(Trigger.isInsert || a.AccountId != Trigger.Old[0].AccountId || a.Z_Account_Norm__c == null) {
                if(a.AccountId != null) {
                    String nameAccountInst = [Select Name from Account where Id = :a.AccountId limit 1].Name;
                    a.Z_Account_Norm__c = Normalization.BasicNormalize(nameAccountInst );
                    String pIvaInst = [Select Z_Partita_Iva__c from Account where Id = :a.AccountId limit 1].Z_Partita_Iva__c;
                    a.Z_Partita_Iva_Installatore__c = pIvaInst;
                    a.Z_Partita_Iva_Installatore_Norm__c = Normalization.BasicNormalize(pIvaInst );
                } else {
                    a.Z_Account_Norm__c = null;
                    a.Z_Partita_Iva_Installatore__c = null;
                    a.Z_Partita_Iva_Installatore_Norm__c = null;
                }
            }
            
            // Normalizzo il Nome impianto
            a.Z_Nome_Impianto_Norm__c = Normalization.BasicNormalize(a.Name);
                        
            // Normalizzo Codice Impianto
            a.Z_Codice_Impianto_Normalizzato__c = Normalization.BasicNormalize(a.Z_Cod_Impianto__c);

            // Normalizzo la Località Impianto
            if(a.Z_Localita_Impianto__c != null && a.Z_Localita_Impianto__c != '')
                a.Z_Localita_Impianto_Norm__c = Normalization.BasicNormalize(a.Z_Localita_Impianto__c);

            // Il Cliente Finale su CRM prevale sempre sul Proprietario non fatturabile
            // Normalizzo il Cliente Finale e la sua P.Iva
            if(Trigger.isInsert || a.Z_Cliente_Finale__c != Trigger.Old[0].Z_Cliente_Finale__c || a.Z_Cliente_Finale_Normalizzato__c == null) {
                if(a.Z_Cliente_Finale__c != null) {
                    String nameCliFin = [Select Name from Account where Id = :a.Z_Cliente_Finale__c limit 1].Name;
                    a.Z_Cliente_Finale_Normalizzato__c = Normalization.BasicNormalize(nameCliFin );
                    String pIvaCliFin = [Select Z_Partita_Iva__c from Account where Id = :a.Z_Cliente_Finale__c limit 1].Z_Partita_Iva__c;
                    a.Z_Partita_Iva_Cli_Finale__c = pIvaCliFin;
                    a.Z_Partita_Iva_Cli_Finale_Norm__c = Normalization.BasicNormalize(pIvaCliFin );
                } else {
                    a.Z_Cliente_Finale_Normalizzato__c = null;
                    a.Z_Partita_Iva_Cli_Finale__c = null;
                    a.Z_Partita_Iva_Cli_Finale_Norm__c = null;
                }
            }
            
            // Se il cliente finale non è scelto da CRM ma come 'Proprietario' non fatturabile allora normalizzo il campo di ricerca
            // con la Ragione Sociale e se anche questa non è specificata normalizzo con il Cognome
            if(a.Z_Cliente_Finale__c != null) { 
                Account acc = [select Id, Z_IDCliente__c from Account where Id = :a.Z_Cliente_Finale__c];            
                //if(a.Z_Cliente_Finale__c == null) {
                if(acc.Z_IDCliente__c == Cost.CLINONACRM) {  // Cli 7777-001
                    a.Z_Partita_Iva_Cli_Finale__c = null;
                    a.Z_Partita_Iva_Cli_Finale_Norm__c = null;
                    if(a.Z_Ragione_Sociale_Proprietario__c != null && a.Z_Ragione_Sociale_Proprietario__c != '') {
                        a.Z_Cliente_Finale_Normalizzato__c = Normalization.BasicNormalize(a.Z_Ragione_Sociale_Proprietario__c);
                    } else {
                        a.Z_Cliente_Finale_Normalizzato__c = Normalization.BasicNormalize(a.Z_Cognome_Cliente_Finale__c);
                    }
                }
            }
            
            // Aggiorno i campi ORIGINE
            if(trigger.isInsert) {
            
                String profileId = UserInfo.getProfileId();
                String profileName = [Select Name, Id From Profile Where Id = :profileId].Name;
                    
                // Call Center
                if(profileName.startsWith('Z_STC_FO')) {
                    origine = 'Call Center';
                    a.Z_Origine__c = '1';
                }
            
                // WS MyHomeWeb
                //23/05/2014:ABorsani:aggiunto criterio per modificare il valore in caso di utilizzo sui ws eCommerce
                if(!VariabiliStatiche.runWsEcomm){ 
	                if(profileName.startsWith('Z_WS')) {
	                    origine = 'Sito MHWeb';
	                    a.Z_Origine__c = '2';
	                } 
                }else
                	a.Z_Origine__c = 'e-commerce';
                
                // Centri Assistenza Tecnica       
                if(profileName.startsWith('Z_CAT')) {
                    origine = 'Centro AssistenzaTecnica';
                    a.Z_Origine__c = '3';
                }
    
                // Back Office       
                if(profileName.startsWith('Z_STC_BO') || profileName.startsWith('Z_STC_ADM') || profileName.startsWith('Z_STC_FO_ADM')) {
                    origine = 'Back Office';
                    a.Z_Origine__c = '4';
                }
    
                // Metasystem       
                if(profileName == 'Z_DCI_MSE') {
                    origine = 'UPS - Metasystem';
                    a.Z_Origine__c = '5';
                }
    
                // Direzione Commerciale       
                if(profileName == 'Z_DCI' || profileName == 'Z_DCI_COMMERCIALE') {
                    origine = 'Direzione Commerciale';
                    a.Z_Origine__c = '6';
                }
    
                // Funzionari
                if(profileName.startsWith('Z_FTC')) {
                    origine = 'Funzionario';
                    a.Z_Origine__c = '7';
                }
    
                // Amministratore
                if(profileName.startsWith('Amm')) {
                    origine = 'Amministratore';
                    a.Z_Origine__c = '8';
                }
            
            }       

            // Controllo se esiste già un Impianto con quel codice normalizzato e con la stessa origine
            // num può essere uguale a 1 o 0 in quanto non ci possono essere più Impianti con lo stesso codice.
            /*Integer num = [ select count() from Asset
                            where Z_Codice_Impianto_Normalizzato__c = :a.Z_Codice_Impianto_Normalizzato__c
                              and Z_Origine__c = :a.Z_Origine__c
                              and id != :a.Id limit 1 ];
            
            // Se esiste un Impianto con quel codice visualizzo messaggio di errore
            String msg = 'Codice Impianto già esistente per l\'origine: '+origine;
            if (num > 0) a.addError(msg);
            */
        }
    //}
}