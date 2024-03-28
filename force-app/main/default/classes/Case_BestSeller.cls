/***************************
    Creata da: Ramona
    Data Creazione: giugno 2013
    Data Modifica: giugno 2016 
    Classe di test: test_bestseller
 ***************************/
/*
    Questa classe gestisce le mail provenienti da internet, sito MYBTICINO, aventi oggetto:
    MyBticino_doc, MyBticino_Prev, BestSeller_HelpDesk (attualmente non utilizzato)
    RESIDENZIALE : MyBticino_prev_AI, MyBticino_prev_Nuvo
    TERZIARIO: MyBticino_prev_HRM, MyBticino_prev_KNX, MyBticino_prev_Ospedaliero, MyBticino_prev_Btnet

    Il tracciato della mail è:
    <0>RagioneSocialeGG<1>Indirizzo_Cliente<2>CAP_Cliente<3>Comune_Cliente<4>Provincia_Cliente<5>
    Telefono_cliente<6>Email_GG<7>Nome_Cliente<8>Cognome_Cliente<9>Esigenza Cliente<10>TipoPreventivo<11>
    IdContatto<12>Riferimento installatore<13>Cantiere<14>NumeroQuadri<stop>
    
    //Commentata parte causa rilascio mybt del 04/05/2018

    Per differenziare la provenienza del tkt, nell'oggetto del tkt viene inserito l'oggetto della mail.  

*/
global class Case_BestSeller implements Messaging.InboundEmailHandler {

    global Messaging.InboundEmailResult handleInboundEmail(Messaging.inboundEmail email,Messaging.InboundEnvelope env)
    {
        // Create an inboundEmailResult object for returning the result of the Force.com Email Service
        Messaging.InboundEmailResult result = new Messaging.InboundEmailResult();

        //metodo per la gestione delle regole di assegnazione delle code
        Database.DMLOptions dmo = new Database.DMLOptions();
        dmo.assignmentRuleHeader.useDefaultRule= true;

        String RagSoc;
        String Indirizzo;
        String Cap;
        String Localita;
        String Provincia;
        String Telefono;
        String Mail;
        String Nome;
        String Cognome;
        String EsigenzaCliente;
        String TipoPreventivo;
        String IDContact;
        String RifInst;
        String Cantiere;
        String NQuadri;
        
        String Origine;
        String Servizio;
        String Oggetto;
        String Priorita;
        
        Boolean BODomotica = false;
        
        List <Messaging.InboundEmail.TextAttachment> allegati = new List <Messaging.InboundEmail.TextAttachment>();
        if (email.TextAttachments!= null) 
            allegati =  email.TextAttachments;
            
        List <Messaging.InboundEmail.BinaryAttachment> allbi = new List <Messaging.InboundEmail.BinaryAttachment>();
        if (email.BinaryAttachments!= null)
            allbi = email.BinaryAttachments;
        
        System.debug ( '********RAMONA allbi ' + allbi);

        Case c = null;
        // Si recuperano le informazioni all'interno della mail strutturata e le si assegnano alle relative variabili
        try
            {
             RagSoc = email.plainTextBody.substring(email.plainTextBody.indexOf('<0>')+3, email.plainTextBody.indexOf('<1>')).trim();
             Indirizzo = email.plainTextBody.substring(email.plainTextBody.indexOf('<1>')+3, email.plainTextBody.indexOf('<2>')).trim();
             Cap = email.plainTextBody.substring(email.plainTextBody.indexOf('<2>')+3, email.plainTextBody.indexOf('<3>')).trim();
             Localita = email.plainTextBody.substring(email.plainTextBody.indexOf('<3>')+3, email.plainTextBody.indexOf('<4>')).trim();
             Provincia = email.plainTextBody.substring(email.plainTextBody.indexOf('<4>')+3, email.plainTextBody.indexOf('<5>')).trim();
             Telefono = email.plainTextBody.substring(email.plainTextBody.indexOf('<5>')+3, email.plainTextBody.indexOf('<6>')).trim();             
             Mail = email.plainTextBody.substring(email.plainTextBody.indexOf('<6>')+3, email.plainTextBody.indexOf('<7>')).trim();            
             Nome = email.plainTextBody.substring(email.plainTextBody.indexOf('<7>')+3, email.plainTextBody.indexOf('<8>')).trim();
             Cognome = email.plainTextBody.substring(email.plainTextBody.indexOf('<8>')+3, email.plainTextBody.indexOf('<9>')).trim();
             EsigenzaCliente = email.plainTextBody.substring(email.plainTextBody.indexOf('<9>')+3, email.plainTextBody.indexOf('<10>')).trim();
             TipoPreventivo = email.plainTextBody.substring(email.plainTextBody.indexOf('<10>')+4, email.plainTextBody.indexOf('<11>')).trim();
             IDContact = email.plainTextBody.substring(email.plainTextBody.indexOf('<11>')+4, email.plainTextBody.indexOf('<12>')).trim();
             
             //Commentata parte causa rilascio mybt del 04/05/2018
             RifInst = email.plainTextBody.substring(email.plainTextBody.indexOf('<12>')+4, email.plainTextBody.indexOf('<13>')).trim();
             Cantiere = email.plainTextBody.substring(email.plainTextBody.indexOf('<13>')+4, email.plainTextBody.indexOf('<14>')).trim();
             NQuadri = email.plainTextBody.substring(email.plainTextBody.indexOf('<14>')+4, email.plainTextBody.indexOf('<stop>')).trim();
             
             System.debug ( '********RAMONA RifInst ' + RifInst);
             System.debug ( '********RAMONA EsigenzaCliente 1111 ' + EsigenzaCliente);
             System.debug ( '********RAMONA RagSoc ' + RagSoc);
             
             

             }
        catch (System.StringException e)
            {
             EsigenzaCliente = email.plainTextBody;
             System.debug('No <stop> in email: ' + e);
            }
            
        // new Task object to be created
        //Case[] newCase = new Case[0];
            // Try to lookup any contacts based on the email from address
            // If there is more than 1 contact with the same email address
            // an exception will be thrown and the catch statement will be called
           
           List<Account> aCon = new List<Account>();
           List<Contact> cont = new List<Contact>();
           List<Attachment> listAtt = new List<Attachment>();
           
           if (email.subject == 'MyBticino_doc')
                   {
                       Origine = 'Internet';
                       Servizio = 'Ticket WEB da processare';
                       Oggetto = 'ZED FO Commerciale';
                       Priorita = 'Standard';
                   }
           if (email.subject == 'MyBticino_prev')
           {
               if (TipoPreventivo == 'Quadri')
               {
                   Origine = 'Internet';
                   Servizio = 'Preventivi Quadri';
                   Oggetto = 'ZED FO Preventivazione Quadri/Automazione'; 
                   Priorita = 'Standard';
               }
               if (TipoPreventivo == 'MH')
               {
                   Origine = 'Internet';
                   Servizio = 'Preventivi My Home';
                   Oggetto = 'ZED FO Preventivazione My Home';
                   Priorita = 'Standard';
               }
               if (TipoPreventivo == 'Videocit_Tvcc')
               {
                   Origine = 'Internet';
                   Servizio = 'Preventivi Video';
                   Oggetto = 'ZED FO Preventivazione Videocitofonia'; 
                   Priorita = 'Standard'; 
               }
               
           }
           
           if (email.subject == 'MyBticino_prev_AI')
           {
             if (TipoPreventivo == 'Antifurto_Filare')
               {
                   Origine = 'Servizi WEB';
                   Servizio = 'Preventivi My Home';
                   Oggetto = 'ZED BO Preventivazione Domotica/Sistemi Integrati'; 
                   Priorita = 'Standard'; 
                   BODomotica = true;
               }
           }    
           
           if (email.subject == 'MyBticino_prev_Nuvo')
           {
             if (TipoPreventivo == 'Nuvo' )
               {
                   Origine = 'Servizi WEB';
                   Servizio = 'Preventivi My Home';
                   Oggetto = 'ZED BO Preventivazione Domotica/Sistemi Integrati'; 
                   Priorita = 'Standard'; 
                   BODomotica = true;
               }
           }    
           
           if (email.subject == 'MyBticino_prev_KNX')
           {    
               if (TipoPreventivo == 'KNX')
                   {
                       Origine = 'Servizi WEB';
                       Servizio = 'Preventivi Terziario';
                       Oggetto = 'ZED BO Preventivazione Terziario'; 
                       Priorita = 'Standard'; 
                   }
           }
           
           if (email.subject == 'MyBticino_prev_Ospedaliero')
           {    
               if (TipoPreventivo == 'Chiamata_Ospedaliera')
                   {
                       Origine = 'Servizi WEB';
                       Servizio = 'Preventivi Terziario';
                       Oggetto = 'ZED BO Preventivazione Terziario'; 
                       Priorita = 'Standard'; 
                   }
           }
           
           if (email.subject == 'MyBticino_prev_Btnet')
           {    
               if (TipoPreventivo == 'Btnet')
                   {
                       Origine = 'Servizi WEB';
                       Servizio = 'Preventivi Terziario';
                       Oggetto = 'ZED BO Preventivazione Terziario'; 
                       Priorita = 'Standard'; 
                   }
           }
           
           if (email.subject == 'MyBticino_prev_HRM')
           {    
               if (TipoPreventivo == 'HRM')
                   {
                       Origine = 'Servizi WEB';
                       Servizio = 'Preventivi Terziario';
                       Oggetto = 'ZED BO Preventivazione Terziario'; 
                       Priorita = 'Standard'; 
                   }
           }
           
           
                   
           /*if (email.subject == 'BestSeller_HelpDesk')
           {
               Origine = 'Internet';
               Servizio = 'Problema Prodotto';
               Oggetto = 'ZED FO Help Desk';
               Priorita = 'Orario Specifico';
           }*/
           
           
           System.debug ( '********RAMONA Origine ' + Origine);
           System.debug ( '********RAMONA Servizio ' + Servizio);
           System.debug ( '********RAMONA Oggetto ' + Oggetto);
           
           System.debug ( '********RAMONA email.subject ' + email.subject);
           System.debug ( '********RAMONA IDContact ' + IDContact);
           
           
           //Verifico che il valore di IDContact sia un ID contatto
           Id tmpId; 
           sObject sObj;
           try{
               tmpId = (Id) IDContact;      
               System.debug('********************* RAMONA tmpId 2 ' + tmpId );
               sObj = tmpId.getSObjectType().newSObject();    
               if(sObj instanceof Contact) //L'id fa riferimento ad un contatto
                 {              
                   System.debug('********************* RAMONA primo IF contatto ' );
                   cont = [Select Id, AccountId, Z_Stato_Nominativo__c
                   From Contact  
                   Where Id = :tmpId limit 1];
                 }//if(sObj instanceof Contact)
           }catch (System.StringException e)
            {
             System.debug('catch: ' + e);
            }
  
           //se la lista contatti è vuota Verifico l'ID Account 
           if (cont.isEmpty())
           {  
               try{
               tmpId = (Id) IDContact;      
               System.debug('*********************tmpId 3 ' + tmpId );
               sObj = tmpId.getSObjectType().newSObject();    
               if(sObj instanceof Account) //L'id fa riferimento ad un account
                 {              
                   System.debug('*********************primo IF account  ' );
                   aCon = [Select Id, Z_Stato_Cliente__c
                   From Account  
                   Where Id = :tmpId limit 1];
                 }//if(sObj instanceof Account)
               }catch (System.StringException e)
                {
                 System.debug('catch: ' + e);
                } 

               if (!aCon.isEmpty())    
                {
                  //controllo che non sia in stato "NON ATTIVO"
                  if(aCon[0].Z_Stato_Cliente__c==Cost.cliAttivo)
                  {
                   //Se trovo corrispondenza con una mail all'interno del DB recupero i dati e popolo la 
                   //sezione dell'Account
                   //se non trova nulla crea un tkt popolando la sezione 'utente finale' 
           
                   
                   
                   //if (!aCon.isEmpty())    
                    //{
                      c = new Case(
                         Z_Esigenza_Cliente__c = EsigenzaCliente + ' - ' + Telefono,
                         Priority = Priorita,
                         Status = 'Da Assegnare',
                         Subject = email.subject,
                         Origin = Origine,
                         Z_Caso_Servizio__c = Servizio,
                         Z_Caso_Oggetto__c = Oggetto, 
                         AccountId = aCon[0].Id,
                         Z_Email_UteFin_2__c = Mail,
                         Z_Caso_Rif_Cliente__c = Nome + ' ' + Cognome,
                         Z_CliFinale__c = RifInst,
                         
                         //Commentata parte causa rilascio mybt del 04/05/2018
                         Z_Cantiere__c = Cantiere,
                         //27/06/18 EScudo: fixed in case String is not set
                         Z_NumQuadriLoc__c = String.isBlank(NQuadri)? 0: Decimal.valueOf(NQuadri),                       
                         
                         //05/03/2019 RTocchella
                     	 Z_Caso_BoDomotica__c = BODomotica,
                     
                         Z_Tkt_BestSeller__c = true
                         );
                   // }
                    
                    
                }//if(aCon[0].Z_Stato_Cliente__c==Cost.cliAttivo)
            } //if (!aCon.isEmpty()) 
            }//if (cont.isEmpty())
            else
                {   
                    System.debug('*********************RAMONA else contact' + Telefono );
                    c = new Case(
                     Z_Esigenza_Cliente__c = EsigenzaCliente + ' - ' + Telefono,
                     Priority = Priorita,
                     Status = 'Da Assegnare',
                     Subject = email.subject,
                     Origin = Origine,
                     Z_Caso_Servizio__c = Servizio,
                     Z_Caso_Oggetto__c = Oggetto, 
                     ContactId = cont[0].Id,
                     AccountId = cont[0].AccountId,
                     Z_Email_UteFin_2__c = Mail,
                     Z_Caso_Rif_Cliente__c = Nome + ' ' + Cognome,
                     Z_CliFinale__c = RifInst,
                     
                     //Commentata parte causa rilascio mybt del 04/05/2018
                     Z_Cantiere__c = Cantiere,
                     //27/06/18 EScudo: fixed in case String is not set
                     Z_NumQuadriLoc__c = String.isBlank(NQuadri)? 0: Decimal.valueOf(NQuadri),
                     
                     //05/03/2019 RTocchella
                     Z_Caso_BoDomotica__c = BODomotica,
                     
                     Z_Tkt_BestSeller__c = true
                     );     
                } //else
            
            // Insert the new Case and it will be created and appended to the Case record
            if (c != null){ 
                 system.debug('ALB - c: '+c);
                 c.setOptions(dmo);
                 insert c;
            
            
            if(!allegati.isempty())
            {
                //allegati di testo
                for (Messaging.InboundEmail.TextAttachment att : allegati)
                {
                    Attachment allegato = new Attachment();
                    allegato.Name = att.fileName;
                    allegato.ContentType = att.mimeTypeSubType;
                    allegato.Body = Blob.Valueof(att.body);
                    allegato.parentId = c.Id;
                    listAtt.add(allegato);
                }
              insert listAtt;
              listAtt.clear();
            }

   
            if(!allbi.isempty())
            {
                //allegati di binari
                for (Messaging.InboundEmail.BinaryAttachment att : allbi)
                {
                    Attachment allegato = new Attachment();
                    allegato.Name = att.fileName;
                    allegato.ContentType = att.mimeTypeSubType;
                    allegato.Body = att.body;
                    allegato.parentId = c.Id;
                    listAtt.add(allegato);
                }
                
              insert listAtt;
            }
            
            }
            System.debug('RAMONA New Case Object: ' + c);
          
            // Set the result to true, no need to send an email back to the user with an error messag
            result.success = true;

            // Return the result for the Force.com Email Service
            return result;
        
  }
 }