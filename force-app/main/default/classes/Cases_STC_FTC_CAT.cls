/***************************
    Creata da: Ramona
    Data: 19 ottobre 2010
 ***************************/
/*
 Classe per la gestione delle e-mail che creano tkt "in casella".
 Le mail provengono dal sistema telefonico Genesys.

 Il tracciato della e-mail è: 
 <0>DAS<1>PWD<2>ANI<3>DNIS<4>TIPO<stop> (DAS, PWD, ANI=Numero telefono chiamante,DNIS=Numero telefono operatore chiamato)
 In base alla DAS viene differenziato l'oggetto all'interno del tkt.
 Il tkt è in stato Da Assegnare.
 
 Classe di test: Test_CallCenter
*/

global class Cases_STC_FTC_CAT implements Messaging.InboundEmailHandler {

    global Messaging.InboundEmailResult handleInboundEmail (Messaging.inboundEmail email,Messaging.InboundEnvelope env)
    {
        // Create an inboundEmailResult object for returning the result of the Force.com Email Service
        Messaging.InboundEmailResult result = new Messaging.InboundEmailResult();
        
        //metodo per la gestione delle regole di assegnazione delle code
        Database.DMLOptions dmo = new Database.DMLOptions();
        dmo.assignmentRuleHeader.useDefaultRule= true;
        
        String DAS;
        String PWD;
        String ANI;
        String DNIS;
        //Ramona - 21/03/2012
        String TIPO;
        
        String Oggetto;
        String Servizio;
        String Priorita;
        String SMS;
        Case c = null;
        Z_Sollecito__c sollecito = null;
        
        String DescB = '';
        
        System.debug('*******inizio ');
        // Si recuperano le informazioni all'interno della mail strutturata e 
        // le si assegnano alle relative variabili
        try
            {   
             DAS = email.plainTextBody.substring(email.plainTextBody.indexOf('<0>')+3, email.plainTextBody.indexOf('<1>')).trim();
             //System.debug('******* DAS= '+ DAS);  
             
             PWD = email.plainTextBody.substring(email.plainTextBody.indexOf('<1>')+3, email.plainTextBody.indexOf('<2>')).trim();
             //System.debug('******* PWD ='+ PWD );  
             
             ANI = email.plainTextBody.substring(email.plainTextBody.indexOf('<2>')+3, email.plainTextBody.indexOf('<3>')).trim();
             //System.debug('******* ANI ='+ ANI );
             
             DNIS = email.plainTextBody.substring(email.plainTextBody.indexOf('<3>')+3, email.plainTextBody.indexOf('<4>')).trim();
             //System.debug('******* DNIS ='+ DNIS );
             
             TIPO = email.plainTextBody.substring(email.plainTextBody.indexOf('<4>')+3, email.plainTextBody.indexOf('<stop>')).trim();
             //System.debug('******* TIPO ='+ TIPO );
             //verifico che sia una chiamata urgente o no
             if(TIPO == 'URGENTE')
             {Priorita = 'Alta';}
             else {Priorita = 'Standard';}
             
             
             
            }
        catch (System.StringException e)
        {
            System.debug('*******No <stop> in email: ' + e);
        }
            
        // Creazione nuovo Caso
        Case[] newCase = new Case[0];
        
        //In base al valore del campo DAS setto l'oggetto del caso
        if(DAS == '0'|| DAS == '2')
             {Oggetto = 'ZED BO Home System/Terziario';
              Servizio = 'Problema Prodotto';
              DescB = 'TER - '; }      
        if(DAS == '1' || DAS =='3')
             {Oggetto = 'ZED BO Home System/Terziario';
              Servizio = 'Problema Prodotto';
              DescB = 'HS - '; }
        if(DAS == '4')
             {Oggetto = 'ZED BO Protezione Potenza';
              Servizio = 'Problema Prodotto';}
        if(DAS == '5')
             {Oggetto = 'ZED BO Serie Civili';
              Servizio = 'Problema Prodotto';}   
        if(DAS == '7')
             {Oggetto = 'ZED BO UPS';
              Servizio = 'Postvendita UPS';} 
        if(DAS == '6')
             {Oggetto = 'ZED BO Preventivazione UPS';
              Servizio = 'Prevendita UPS';}            
        System.debug('******* Oggetto ='+ Oggetto );
        System.debug('******* Servizio ='+ Servizio );      
        /*** Verifico l'oggetto della mail.
          ** Btcallmail - create ticket TPC1 --> è un FTC o una Agenzia
          ** Btcallmail - create ticket TPC3 --> è un CAT
          ** Se l'utente che chiama è un CAT verifico tramite CS se è a BIC 
          ** Se l'utente che chiama è un FTC verifico tramite il numero di cartellino se è a BIC
          ** Il cartellino viene preso dalla tabella Nominativi, perchè gli FTC vengono aggiornati
          ** in modo automatico tramite interfaccia direttamente da THR. 
          ** Nel campo CS viene riportato il codice cartellino
          ** In entrambi i casi popolo la sezione Account */
                
        if (DNIS != null && DNIS != '')
            {
                SMS = DNIS + '@sms.kqumg.it';
            }
        else
        {      
            if (ANI != null && ANI != '')
            {
                SMS = ANI + '@sms.kqumg.it';
            }
         }        
                            
        if(email.subject == 'Btcallmail - create ticket TPC1')
        {    
            
            system.debug('$$$ PWD '+PWD);
            //chi chiama é un FTC
            System.debug('******* chi chiama é un FTC = '+ email.subject ); 
            List<Contact> aCon = [Select Id, AccountId
                                  From Contact
                                  Where Z_Codice_Servizi_Contatto__c = :PWD
                                  Limit 1];  
            system.debug('$$$ aCon '+aCon);
            if (!aCon.isEmpty())    
            {              
                // AFranzini - 30.06.2011: Se l'FTC, identificandosi con il suo codice servizi nominativo,
                // ha già aperto un tkt con il flag 'Tkt In Casella' alzato allora ci inserisco un SOLLECITO
                
                //12/07/2012:ABorsani:Creo un sollecito solo se lo stato è "Da Assegnare" 
                List<Case> cOld = [Select Id, Z_TktCasella__c, Status, Z_Account_Codice_Servizi__c 
                             From Case 
                             Where Z_CS_Nominativo__c = :PWD and 
                                   Z_TktCasella__c = true and 
                                   Status NOT IN ('Chiuso','Completo') limit 1];
                if(!cOld.IsEmpty()) {
                    
                    date myDateTime = date.Today();
                    
                    //12/07/2012:ABorsani:Creo un sollecito solo se lo stato è "Da Assegnare"
                    if(cOld[0].Status!=Cost.Caso_Status_Assegn)
                    
                        // Creo un nuovo tkt
                        c = new Case(
                            Priority = Priorita,
                            Subject = DescB + 'FTC',                         
                            Status = 'Da Assegnare',
                            Origin = 'STC FTC-CAT',
                            Z_Caso_Servizio__c = Servizio,
                            Z_Caso_Oggetto__c = Oggetto,
                            Z_Esigenza_Cliente__c = ANI + ' --- Telefono: ' + DNIS , 
                            ContactId = aCon[0].Id,
                            AccountId = aCon[0].AccountId,
                            Z_TktCasella__c = true,
                            Z_CS_Nominativo__c = PWD,
                            Z_Utente_Finale_Telefono__c = DNIS,
                            Z_Caso_SMSMHClasseA__c = SMS
    
                            );
    
                    else{
                        
                        String msg = 'Chiamata di sollecito del '+myDateTime.format();
                        
                        sollecito = new Z_Sollecito__c(Z_Id_Caso__c = cOld[0].Id, Testo_Sollecito__c = msg,Z_SMS_Genesys__c = SMS );
                    } 
                    
                } else 
                    // Creo un nuovo tkt
                    c = new Case(
                        Priority = Priorita,
                        //Subject = email.subject,
                        Subject = DescB + 'FTC',                         
                        Status = 'Da Assegnare',
                        Origin = 'STC FTC-CAT',
                        Z_Caso_Servizio__c = Servizio,
                        Z_Caso_Oggetto__c = Oggetto,
                        Z_Esigenza_Cliente__c = ANI + ' --- Telefono: ' + DNIS , 
                        ContactId = aCon[0].Id,
                        AccountId = aCon[0].AccountId,
                        Z_TktCasella__c = true,
                        Z_CS_Nominativo__c = PWD,
                        Z_Utente_Finale_Telefono__c = DNIS,
                        Z_Caso_SMSMHClasseA__c = SMS

                        );
                
            }
            else
            {
               // Se l'FTC non viene riconosciuto apro un tkt come 'Utente Sconosciuto'
               c = new Case(
                 Priority = Priorita,                      
                 Status = 'Da Assegnare',
                 Origin = 'STC FTC-CAT',
                 Z_Caso_Servizio__c = Servizio,
                 Z_Caso_Oggetto__c = Oggetto,
                 Z_Esigenza_Cliente__c = 'Riferimento Cliente ' + PWD + ' --- Telefono: ' + DNIS ,                  
                 Z_Utente_Finale_RagSoc__c = 'Utente Sconosciuto',
                 Z_TktCasella__c = true,  
                 Z_Utente_Finale_Telefono__c = DNIS,
                 Z_Caso_SMSMHClasseA__c = SMS                     
                 );
            }
                    
        }      

        if(email.subject == 'Btcallmail - create ticket TPC3')
        {
            System.debug('******* chi chiama é un CAT = '+ email.subject );
            //chi chiama é un CAT
            List<Account> aAcc = [Select Id
                      From Account  
                      Where Z_Codice_Servizi__c = :PWD
                      Limit 1];
                         
            if (!aAcc.isEmpty())    
            {
                // AFranzini - 30.06.2011: Se il CAT si identifica con il codice servizi del cliente ed
                // ha già aperto un tkt con il flag 'Tkt In Casella' alzato ci inserisco un SOLLECITO
               
                //12/07/2012:ABorsani:Creo un sollecito solo se lo stato è "Da Assegnare" 
                List<Case> cOld = [Select Id, Z_TktCasella__c, Status, Z_Account_Codice_Servizi__c 
                               From Case 
                               Where Z_Account_Codice_Servizi__c = :PWD and 
                                     Z_TktCasella__c = true and 
                                     Status NOT IN ('Chiuso','Completo') limit 1];
                if(!cOld.IsEmpty()) {
                    date myDateTime = date.Today();
                    //12/07/2012:ABorsani:Creo un sollecito solo se lo stato è "Da Assegnare"
                    if(cOld[0].Status!=Cost.Caso_Status_Assegn)
                        // Creo un nuovo tkt
                        c = new Case(
                            Priority = Priorita,
                            //Subject = email.subject,
                            Subject = DescB + 'CAT',                         
                            Status = 'Da Assegnare',
                            Origin = 'STC FTC-CAT',
                            Z_Caso_Servizio__c = Servizio,
                            Z_Caso_Oggetto__c = Oggetto,
                            Z_Esigenza_Cliente__c = ANI + ' --- Telefono: ' + DNIS , 
                            AccountId = aAcc[0].Id,
                            Z_CAT__c = true,
                            Z_TktCasella__c = true,
                            Z_Utente_Finale_Telefono__c = DNIS,
                            Z_Caso_SMSMHClasseA__c = SMS);

                    else{
                        String msg = 'Chiamata di sollecito del '+myDateTime.format();
                        sollecito = new Z_Sollecito__c(Z_Id_Caso__c = cOld[0].Id, Testo_Sollecito__c = msg,Z_SMS_Genesys__c = SMS  );
                    }
                    
                } else 
                    // Creo un nuovo tkt
                    c = new Case(
                        Priority = Priorita,
                        //Subject = email.subject,
                        Subject = DescB + 'CAT',                         
                        Status = 'Da Assegnare',
                        Origin = 'STC FTC-CAT',
                        Z_Caso_Servizio__c = Servizio,
                        Z_Caso_Oggetto__c = Oggetto,
                        Z_Esigenza_Cliente__c = ANI + ' --- Telefono: ' + DNIS , 
                        AccountId = aAcc[0].Id,
                        Z_CAT__c = true,
                        Z_TktCasella__c = true,
                        Z_Utente_Finale_Telefono__c = DNIS,
                        Z_Caso_SMSMHClasseA__c = SMS);
                
            }
            else
            {
                System.debug('Sono nell  else1' );
                List<Contact> aCon = [Select Id, AccountId
                      From Contact
                      Where Z_Codice_Servizi_Contatto__c = :PWD
                      Limit 1];  
                              
                if (!aCon.isEmpty())    
                {
                    // AFranzini - 30.06.2011: Se il CAT si identifica con il suo codice servizi nominativo ed 
                    // ha già aperto un tkt con il flag 'Tkt In Casella' alzato ci inserisco un SOLLECITO
                    
                    //12/07/2012:ABorsani:Creo un sollecito solo se lo stato è "Da Assegnare" 
                    List<Case> cOld = [Select Id, Z_TktCasella__c, Status, Z_Account_Codice_Servizi__c 
                             From Case 
                             Where Z_CS_Nominativo__c = :PWD and 
                                   Z_TktCasella__c = true and 
                                   Status NOT IN ('Chiuso','Completo') limit 1];
                    if(!cOld.IsEmpty()) {
                        date myDateTime = date.Today();
                        
                        //12/07/2012:ABorsani:Creo un sollecito solo se lo stato è "Da Assegnare"
                        if(cOld[0].Status!=Cost.Caso_Status_Assegn)
                            // Creo un nuovo tkt
                            c = new Case(
                                Priority = Priorita,
                                //Subject = email.subject,
                                Subject = DescB + 'CAT',                         
                                Status = 'Da Assegnare',
                                Origin = 'STC FTC-CAT',
                                Z_Caso_Servizio__c = Servizio,
                                Z_Caso_Oggetto__c = Oggetto,
                                Z_Esigenza_Cliente__c = ANI + ' --- Telefono: ' + DNIS , 
                                ContactId = aCon[0].Id,
                                AccountId = aCon[0].AccountId,
                                Z_CAT__c = true,
                                Z_TktCasella__c = true,
                                Z_CS_Nominativo__c = PWD,
                                Z_Utente_Finale_Telefono__c = DNIS,
                                Z_Caso_SMSMHClasseA__c = SMS );
                        else{
                        
                            String msg = 'Chiamata di sollecito del '+myDateTime.format();
                            sollecito = new Z_Sollecito__c(Z_Id_Caso__c = cOld[0].Id, Testo_Sollecito__c = msg,Z_SMS_Genesys__c = SMS );
                        }
                        
                    } else
                        // Creo un nuovo tkt
                        c = new Case(
                            Priority = Priorita,
                            //Subject = email.subject,
                            Subject = DescB + 'CAT',                         
                            Status = 'Da Assegnare',
                            Origin = 'STC FTC-CAT',
                            Z_Caso_Servizio__c = Servizio,
                            Z_Caso_Oggetto__c = Oggetto,
                            Z_Esigenza_Cliente__c = ANI + ' --- Telefono: ' + DNIS , 
                            ContactId = aCon[0].Id,
                            AccountId = aCon[0].AccountId,
                            Z_CAT__c = true,
                            Z_TktCasella__c = true,
                            Z_CS_Nominativo__c = PWD,
                            Z_Utente_Finale_Telefono__c = DNIS,
                            Z_Caso_SMSMHClasseA__c = SMS );
                    
                }
                else
                {
                    // Se il CAT non viene riconosciuto apro un tkt come 'Utente Sconosciuto'
                    c = new Case(
                        Priority = Priorita,                      
                        Status = 'Da Assegnare',
                        Origin = 'STC FTC-CAT',
                        Z_Caso_Servizio__c = Servizio,
                        Z_Caso_Oggetto__c = Oggetto,
                        Z_Esigenza_Cliente__c = 'Riferimento Cliente ' + PWD + ' --- Telefono: ' + DNIS ,                  
                        Z_Utente_Finale_RagSoc__c = 'Utente Sconosciuto',
                        Z_CAT__c = true,    
                        Z_TktCasella__c = true,
                        Z_Utente_Finale_Telefono__c = DNIS,
                        Z_Caso_SMSMHClasseA__c = SMS                     
                    );
                }
            }
        }
        
                
        // Insert the new Case and it will be created and appended to the Case record
        if (c != null) {
            c.setOptions(dmo);
            insert c;
        } else
        
            // AFranzini - 30.06.2011: Insert Sollecito al Case esistente
            insert sollecito;
                
        //***************  System.debug('****** New Case Object: ' + newCase );
      
        // Set the result to true, no need to send an email back to the user with an error messag
        result.success = true;

        // Return the result for the Force.com Email Service
        return result;
    }


        /*static testMethod void testTasks() 
        {
            // Create a new email and envelope object
            Messaging.InboundEmail email = new Messaging.InboundEmail();
            Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        
            // Create the plainTextBody and fromAddres for the test
            email.plainTextBody = 'Here is my plainText body of the email';
            email.fromAddress = 'bicmailtocase@gmail.com';
        
            Tasks taskObj = new Tasks();
            taskObj.handleInboundEmail(email, env);
        }*/ 
}