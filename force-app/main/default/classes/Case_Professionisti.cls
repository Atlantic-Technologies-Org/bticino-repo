/***************************************
    Creata da: Ramona
    Data Creazione: settempre 2015
    Classe di test: Test_Professionisti
 ***************************************/
/*
    Questa classe gestisce le mail provenienti da internet, sito Professionisti, aventi oggetto:
    btprof_scrivici, btcrono_scrivici, btappcon_scrivici

    Nota:   btprof_scrivici - richiesta assistenza da parte dei clienti tramite il protale professionisti
            btcrono_scrivici è stato inserito a Maggio 2017 - ??????
            btappcon_scrivici è stato inserito a Giugno 2017 - richiesta proveniente da app classe 300
            btevolvere_scrivici è stato inserito a Novembre 2017 - richiesta proveniente da portale gestito da esterni per tkt di assistenza su Cronotermostato
            btsmarther_scrivici è stato inserito a Dicembre 2017 - richiesta proveniente da app smarther
            btcons_scrivici è stato inserito a Aprile 2018 - richiesta dal sito consumer per la gestione delle richieste con allegati
            livingnow_scrivici è stato inserito a Giugno 2018 - richieste provenienti dal portale Living Now & CONTATTI
            hometouch_scrivici è stato inserito a luglio 2018 - richiesta proveniente da app HOMETOUCH (richiesto da Giulio Colombo)
            btchatbotchiuso_scrivici è stato inserito a Novembre 2018 - richiesta di Croci per la gestione delle richieste proveniente da Chatbot
            btchatbotinoltro_scrivici è stato inserito a Novembre 2018 - richiesta di Croci per la gestione delle richieste proveniente da Chatbot
            IME_scrivici - richiesta assistenza da parte dei clienti tramite il protale IME
            homevoice_scrivici è stato inserito a Maggio 2020 - richiesta proveniente da app homevoice
            bt300EOS_scrivici - è stato inserito a Aprile 2021 - richiesta proveniente da app Netatmo Classe 300EOS
            btMHS1_scrivici - è stato inserito a Aprile 2022 - migrazione in “Home + Control” dell’MyHomeServer1
            btwhatsappchiuso_scrivici - inserito a Aprile 2023 - richiesta proveniente da Baggio per la gestione delle chat Whatsapp gestite dal FO
            btwhatsappinoltro_scrivici - inserito a Aprile 2023 - richiesta proveniente da Baggio per la gestione delle chat Whatsapp gestite dal FO
            btwebchatchiuso_scrivici - inserito a Settembre 2023 - richiesta proveniente da Baggio per la gestione delle webChat gestite dal FO


    Il tracciato della mail è:
    <0>RagioneSociale<1>Indirizzo_Cliente<2>CAP_Cliente<3>Comune_Cliente<4>Provincia_Cliente<5>Telefono_cliente
    <6>Email<7>Nome_Cliente<8>Cognome_Cliente<9>Esigenza Cliente<10>Tipo<11>Id_Contact<stop>

    Per differenziare la provenienza del tkt, nell'oggetto del tkt viene inserito l'oggetto della mail.

    Per i tkt del btappcon_scrivici, btevolvere_scrivici, btsmarther_scrivici,hometouch_scrivici non è presente l'ID SF dell'utente ma solo la mail. Si è deciso di introdurre la ricerca
    anche epr questo campo se gli ID sono campi vuoti e prima di creare un tkt con utente generico.

    //24 agosto 2018
    E' stato introdotta una "impostazione personalizzata" (custom setting) chiamata "NoInsertCaseEmailList" che contiene
    l'elenco dei mittenti che non devono essere presi in considerazione nel caso inviino segnalazioni dall'app. Per questi mittenti
    non verrà aperto alcun tkt

*/
global class Case_Professionisti implements Messaging.InboundEmailHandler {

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

        String Origine;
        String Servizio;
        String Oggetto;
        String Priorita;
        String Stato;


        String Tipologia;
        String DescTipologia;
        String Famiglia;
        String Sistema;
        String Articolo;
        //String TitolareTkt;
        //sObject sObj2;

        Boolean tktEstero = false;
        Boolean insertCase = true; //CRM-1065 (20180821ft) per alcune tipologie non iserisco il case

        List <Messaging.InboundEmail.TextAttachment> allegati = new List <Messaging.InboundEmail.TextAttachment>();
        if (email.TextAttachments!= null){allegati =  email.TextAttachments;}


        List <Messaging.InboundEmail.BinaryAttachment> allbi = new List <Messaging.InboundEmail.BinaryAttachment>();
        if (email.BinaryAttachments!= null){allbi = email.BinaryAttachments;}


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
            IDContact = email.plainTextBody.substring(email.plainTextBody.indexOf('<11>')+4, email.plainTextBody.indexOf('<stop>')).trim();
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
        List<Lead> lead = new List<Lead>();
        List<Attachment> listAtt = new List<Attachment>();

        System.debug ( '********RAMONA1 tktEstero ' + tktEstero);
        System.debug ( '********RAMONA1 TipoPreventivo ' + TipoPreventivo);
        System.debug ( '********RAMONA1 email.subject ' + email.subject);
        System.debug ( '********RAMONA1 Mail  ' + Mail);
        System.debug ( '********RAMONA1 Nome ' + Nome);
        System.debug ( '********RAMONA1 Cognome ' + Cognome);
        System.debug ( '********RAMONA1 IDContact ' + IDContact );

        if (string.isBlank(Nome) || string.isBlank(Cognome)){Nome = 'Utente';Cognome = 'Sconosciuto';}

        //**************************************************************************************************************
        //Tkt WHatapp
        if (email.subject == 'btwhatsappchiuso_scrivici'|| email.subject == 'btwhatsappinoltro_scrivici')
        {
            Origine = 'Digital';
            Servizio = (email.subject == 'btwhatsappchiuso_scrivici'?'Info sul catalogo':'Problema prodotto');
            Oggetto = (email.subject == 'btwhatsappchiuso_scrivici'?'Info whatsapp':'');
            Priorita = 'Standard';
            tktEstero = true;
            Stato = (email.subject == 'btwhatsappchiuso_scrivici'?'Chiuso':'Da Assegnare');
            System.debug ( '********RAMONA12345 tktEstero ' + tktEstero);

            //in base al tipo assegnamo il codice articolo da inserire nel tkt - Caso tkt "btwhatsappchiuso_scrivici"
            if (TipoPreventivo == '1') {Articolo = 'BT-K4500C';}
            if (TipoPreventivo == '2') {Articolo = 'BT-344842';}
            if (TipoPreventivo == '3') {Articolo = 'BT-XW8002';}
            if (TipoPreventivo == '4') {Articolo = 'BT-MYHOMESERVER1';}

            //in base al tipo assegnamo il titolare della coda - Caso tkt "btwhatsappinoltro_scrivici"
            if (TipoPreventivo == '11') {Oggetto = 'BO Serie Civili';}
            if (TipoPreventivo == '12') {Oggetto = 'FO Help Desk';}
            if (TipoPreventivo == '13') {Oggetto = 'BO Home System/Terziario';}
            if (TipoPreventivo == '14') {Oggetto = 'BO Eliot';}
            if (TipoPreventivo == '15') {Oggetto = 'BO Migrazione';}

            System.debug ( '********RAMONA Articolo ' + Articolo );
            System.debug ( '********RAMONA Oggetto ' + Oggetto );

            //recupero dalla struttura prodotto l'ID dell'articolo
            List<Product2> Art = [Select Id From Product2 Where PRODUCTCODE =: Articolo limit 1];
            System.debug('*********RAMONA mail Art WA' + art);

            if(Art.size()>0){Articolo = (email.subject == 'btwhatsappchiuso_scrivici'?Art[0].Id:null);}else {Articolo =null;}
        }   //if (email.subject == 'btwhatsappchiuso_scrivici'|| email.subject == 'btwhatsappinoltro_scrivici')



        //***********************************************************************************************************

        //**************************************************************************************************************
        //Tkt WebChat
        if (email.subject == 'btwebchatchiuso_scrivici')
        {
            Origine = 'Digital';
            Servizio = 'Info sul configuratore';
            Oggetto = 'Info Webchat';
            Priorita = 'Standard';
            tktEstero = true;
            Stato = 'Chiuso';
            System.debug ( '********RAMONA12345 tktEstero ' + tktEstero);
        }   //if (email.subject == 'btwebchatchiuso_scrivici')

        //***********************************************************************************************************


        ///btprof_scrivici
        if (email.subject == 'btprof_scrivici' || email.subject == 'btcrono_scrivici' || email.subject == 'btcons_scrivici' || email.subject == 'livingnow_scrivici'){
            Origine = 'Internet';
            Servizio = 'Ticket WEB da processare';
            Oggetto = 'FO Commerciale';
            Priorita = 'Standard';
            tktEstero = true;
            Stato = 'Da Assegnare';
        }

        if (email.subject == 'IME_scrivici'){
            Origine = 'Servizi WEB';Servizio = 'Ticket WEB da processare';
            Oggetto = 'BO IME';Priorita = 'Standard';
            tktEstero = true;Stato = 'Da Assegnare';
        }
        System.debug ( '********RAMONA tktEstero ' + tktEstero);
        System.debug ( '********RAMONA TipoPreventivo ' + TipoPreventivo);
        System.debug ( '********RAMONA email.subject ' + email.subject);
        System.debug ( '********RAMONA Mail  ' + Mail);
        System.debug ( '********RAMONA Oggetto' + Oggetto);
        System.debug ( '********RAMONA Origine  ' + Origine);

        if ( email.subject == 'btchatbotchiuso_scrivici' || email.subject == 'btchatbotinoltro_scrivici'
                ||( (email.subject == 'btappcon_scrivici' || email.subject == 'btevolvere_scrivici'
                || email.subject == 'btsmarther_scrivici' || email.subject == 'hometouch_scrivici'
                || email.subject == 'homevoice_scrivici' || email.subject == 'bt300EOS_scrivici'
                || email.subject == 'btMHS1_scrivici')
                && (TipoPreventivo == 'IT' || TipoPreventivo == 'it')
        ))
        {
            Origine = 'APP Eliot';
            Servizio = 'Problema Prodotto';
            Oggetto = (email.subject == 'btchatbotchiuso_scrivici'?'Chiarimento/Approfondimento Tecnico':'BO Eliot');
            Priorita = (email.subject == 'btevolvere_scrivici'?'Alta':'Standard');
            tktEstero = true;
            Stato = (email.subject == 'btchatbotchiuso_scrivici'?'Chiuso':'Da Assegnare');

            Tipologia = (email.subject == 'btchatbotchiuso_scrivici'?'Informazioni':'');
            DescTipologia = (email.subject == 'btchatbotchiuso_scrivici'? 'Info APP':'');
            Famiglia = (email.subject == 'btchatbotchiuso_scrivici'?'ELIOT':'');
            Sistema= (email.subject == 'btchatbotchiuso_scrivici'?'CLASSE330X':'');

            //recupero dalla struttura prodotto l'ID dell'articolo BT-344642 (Classe 300X)

            List<Product2> Art = [Select Id From Product2 Where PRODUCTCODE = 'BT-344642' limit 1];
            System.debug('*********RAMONA mail Art' + art);

            if(Art.size()>0){Articolo = (email.subject == 'btchatbotchiuso_scrivici'?Art[0].Id:null);}else {Articolo =null;}

            //CRM-1065 (20180821ft) per alcune tipologie non iserisco il case
            List<NoInsertCaseEmailList__c> emailCsList = NoInsertCaseEmailList__c.getall().values();
            if(emailCsList.size()>0){
                for(NoInsertCaseEmailList__c emailCs:emailCsList){
                    if(String.isNotBlank(Mail) && Mail.equalsIgnoreCase(emailCs.Name)){
                        //if((email.fromAddress).equalsIgnoreCase(emailCs.Name)){
                        insertCase = false;
                        break;
                    }
                }
            }
            system.debug('insertCase ' + insertCase);
            //CRM-1065 (20180821ft) per alcune tipologie non iserisco il case
        }//if(emailCsList.size()>0)

        System.debug ( '********RAMONA3 prorità ' + Priorita);
        //MMARINELLI MODIFICA PER Eliminazione Oggetti ZED - INIZIO
        List<CaseServizioCode__mdt> cscMdt = new List<CaseServizioCode__mdt>();
        List<Group> listGroup = new List<Group>();
        String sOwnerId = '';
        if(Oggetto != null){

            cscMdt = [SELECT Id,Coda__c FROM CaseServizioCode__mdt WHERE Oggetto__c =: Oggetto LIMIT 1];
            if(!cscMdt.isEmpty()){
                listGroup = [SELECT Id FROM Group WHERE Name =:cscMdt[0].Coda__c AND Type = 'Queue'];
            }
            if(!listGroup.isEmpty()){sOwnerId=listGroup[0].Id;}

            //Oggetto deve essere popolato solo nel caso di chatbotchiuso
            System.debug ( '********RAMONA Oggetto2' + Oggetto);

            if (email.subject == 'btchatbotchiuso_scrivici'){
                Oggetto = (email.subject == 'btchatbotchiuso_scrivici' ? Oggetto : '');
                System.debug ( '********RAMONA Oggetto3' + Oggetto);
            }


        } //if(Oggetto != null)

        if(String.isBlank(sOwnerId) && String.isNotBlank(IDContact) && IDContact.startsWith('005')){sOwnerId = IDContact;}
        System.debug ( '********RAMONA sOwnerId' + sOwnerId);
        //MMARINELLI MODIFICA PER Eliminazione Oggetti ZED - INIZIO

        //Verifico che il valore di IDContact sia un ID contatto
        Id tmpId;
        sObject sObj;

        //Verifico che la mail arrivata sia di un cliente IT e non estero. Se è estero (vale solo per i tkt delle app connesse) non fa nulla
        if (tktEstero == true){

            System.debug ( '********RAMONA sono in --> if (tktEstero == true ');

            //Verifico se l'utente è codificato o no
            if (String.isBlank(IDContact) || (String.isNotBlank(IDContact) && IDContact.startsWith('005'))){
                System.debug ( '********RAMONA sono in --> String.isBlank(IDContact) || (String.isNotBlank(IDContact) && IDContact.startsWith(\'005\'))');
                //Verificho che l'email passata sia presente a BIC.
                //Se è presente creo il tkt con i dati del contatto/lead trovato
                //Se non è presente creo un tkt con utente finale (non codificato a BIC)

                if (string.isNotBlank(Mail)){
                    System.debug ( '********RAMONA sono in --> string.isNotBlank(Mail)');
                    // Cerco la mail tra i contatti nei campi:

                    cont = [Select Id, AccountId
                    From Contact
                    Where Z_Email__c = :Mail or Email = :Mail limit 1];
                    System.debug('*********RAMONA mail account ' + cont);

                    if (!cont.isEmpty()){
                        //controllo che non sia in stato "NON ATTIVO"
                        //if(con[0].Z_Stato_Cliente__c==Cost.cliAttivo)
                        //{
                        //Se trovo corrispondenza con una mail all'interno del DB recupero i dati e popolo la
                        //sezione dell'Account
                        //se non trova nulla crea un tkt popolando la sezione 'utente finale'
                        System.debug ( '********RAMONA sono in --> Utente codificato ');

                        c = new Case();
                        c.Z_Esigenza_Cliente__c = EsigenzaCliente;
                        c.Priority = Priorita;
                        c.Status = Stato;
                        c.Subject = email.subject;
                        c.Origin = Origine;
                        c.Z_Caso_Servizio__c = Servizio;
                        c.Z_Caso_Oggetto__c = Oggetto;
                        if(String.isNotBlank(sOwnerId)){c.OwnerId = sOwnerId;}
                        c.AccountId = cont[0].AccountId;
                        c.ContactId = cont[0].Id;
                        c.Z_Utente_Finale_Email__c = Mail;
                        c.Z_Caso_Rif_Cliente__c = Nome + ' ' + Cognome;
                        c.Z_Utente_Finale_Telefono__c = Telefono;
                        c.Z_Tipologia__c = Tipologia;
                        c.Z_Categorizzazione__c = DescTipologia;
                        //c.Z_Caso_Famiglia__c = Famiglia;
                        //c.Z_Caso_Sistema__c = Sistema;
                        c.Articolo__c = Articolo;

                        System.debug('*********RAMONA UTENTE CODIFICATO ' + c);
                        // }
                    } //if (!cont.isEmpty())
                    else{
                        System.debug ( '********RAMONA sono in --> Utente non codificato ');

                        //Utente non codificato
                        c = new Case();
                        c.Z_Esigenza_Cliente__c = EsigenzaCliente;
                        c.Priority = Priorita;
                        c.Status = Stato;
                        c.Subject = email.subject;
                        c.Origin = Origine;
                        c.Z_Caso_Servizio__c = Servizio;
                        c.Z_Caso_Oggetto__c = Oggetto;
                        if(String.isNotBlank(sOwnerId)){c.OwnerId=sOwnerId;}
                        c.Z_Utente_Finale_Indirizzo__c = Indirizzo;
                        c.Z_Utente_Finale_Cap__c = Cap;
                        c.Z_Utente_Finale_Localita__c = Localita;
                        c.Z_Utente_Finale_Provincia__c = Provincia;
                        c.Z_Utente_Finale_Email__c = Mail;
                        c.Z_Utente_Finale_RagSoc__c = Nome + ' ' + Cognome;
                        c.Z_Utente_Finale_Telefono__c = Telefono;
                        c.Z_Tipologia__c = Tipologia;
                        c.Z_Categorizzazione__c = DescTipologia;
                        //c.Z_Caso_Famiglia__c = Famiglia;
                        //c.Z_Caso_Sistema__c = Sistema;
                        c.Articolo__c = Articolo;

                        System.debug('*********RAMONA UTENTE NON CODIFICATO ' + c);
                    }//else

                }//If (string.isNotBlank(Mail))
                else{
                    if (email.subject == 'btwhatsappchiuso_scrivici'|| email.subject == 'btwhatsappinoltro_scrivici'
                        || email.subject == 'btwebchatchiuso_scrivici'){
                        System.debug ( '********RAMONA else - caso whatapp con mail vuota ');

                        //Utente non codificato
                        c = new Case();
                        c.Z_Esigenza_Cliente__c = EsigenzaCliente;
                        c.Priority = Priorita;
                        c.Status = Stato;
                        c.Subject = email.subject;
                        c.Origin = Origine;
                        c.Z_Caso_Servizio__c = Servizio;
                        c.Z_Caso_Oggetto__c = Oggetto;
                        if(String.isNotBlank(sOwnerId)){c.OwnerId=sOwnerId;}
                        c.Z_Utente_Finale_Indirizzo__c = Indirizzo;
                        c.Z_Utente_Finale_Cap__c = Cap;
                        c.Z_Utente_Finale_Localita__c = Localita;
                        c.Z_Utente_Finale_Provincia__c = Provincia;
                        c.Z_Utente_Finale_Email__c = Mail;
                        c.Z_Utente_Finale_RagSoc__c = Nome + ' ' + Cognome;
                        c.Z_Utente_Finale_Telefono__c = Telefono;
                        c.Z_Tipologia__c = Tipologia;
                        c.Z_Categorizzazione__c = DescTipologia;
                        //c.Z_Caso_Famiglia__c = Famiglia;
                        //c.Z_Caso_Sistema__c = Sistema;
                        c.Articolo__c = Articolo;

                        System.debug('*********RAMONA Caso Whatapp con email vuota ' + c);
                    }


                }//else (string.isNotBlank(Mail))

            }//if (IDContact == null || IDContact == '')
            else
            {
                System.debug ( '********RAMONA sono in else del isBlank(IdContact) ');
                //utente codificato
                try{

                    //****************
                    //verifico se è un lead
                    tmpId = (Id) IDContact;
                    System.debug('********************* RAMONA tmpId lead ' + tmpId );
                    sObj = tmpId.getSObjectType().newSObject();
                    if(sObj instanceof Lead){
                        System.debug('********************* RAMONA primo IF contatto ' );
                        lead = [Select Id From Lead Where Id = :tmpId limit 1];
                    }//if(sObj instanceof Lead)
                }
                catch (System.StringException e){
                    System.debug('catch: ' + e);
                }


                if (lead.isEmpty()){

                    //********************
                    try{
                        tmpId = (Id) IDContact;
                        System.debug('********************* RAMONA tmpId 2 ' + tmpId );
                        sObj = tmpId.getSObjectType().newSObject();
                        if(sObj instanceof Contact){
                            System.debug('********************* RAMONA primo IF contatto ' );
                            cont = [Select Id, AccountId, Z_Stato_Nominativo__c From Contact Where Id = :tmpId limit 1];
                        }//if(sObj instanceof Contact)
                    }
                    catch (System.StringException e){
                        System.debug('catch: ' + e);
                    }

                    //se la lista contatti è vuota Verifico l'ID Account
                    if (cont.isEmpty()){
                        try{
                            tmpId = (Id) IDContact;
                            System.debug('*********************tmpId 3 ' + tmpId );
                            sObj = tmpId.getSObjectType().newSObject();
                            if(sObj instanceof Account){
                                System.debug('*********************primo IF account  ' );
                                aCon = [Select Id, Z_Stato_Cliente__c From Account Where Id = :tmpId limit 1];
                            }//if(sObj instanceof Account)
                        }
                        catch (System.StringException e){
                            System.debug('catch: ' + e);
                        }

                        if (!aCon.isEmpty()){
                            //controllo che non sia in stato "NON ATTIVO"
                            if(aCon[0].Z_Stato_Cliente__c==Cost.cliAttivo){
                                //Se trovo corrispondenza con una mail all'interno del DB recupero i dati e popolo la
                                //sezione dell'Account
                                //se non trova nulla crea un tkt popolando la sezione 'utente finale'

                                c = new Case();
                                c.Z_Esigenza_Cliente__c = EsigenzaCliente;
                                c.Priority = Priorita;
                                c.Status = Stato;
                                c.Subject = email.subject;
                                c.Origin = Origine;
                                c.Z_Caso_Servizio__c = Servizio;
                                c.Z_Caso_Oggetto__c = Oggetto;
                                if(String.isNotBlank(sOwnerId)){c.OwnerId = sOwnerId;}
                                c.AccountId = aCon[0].Id;
                                c.Z_Utente_Finale_Email__c = Mail;
                                c.Z_Caso_Rif_Cliente__c = Nome + ' ' + Cognome;
                                c.Z_Utente_Finale_Telefono__c = Telefono;
                                c.Z_Tipologia__c = Tipologia;
                                c.Z_Categorizzazione__c = DescTipologia;
                                //c.Z_Caso_Famiglia__c = Famiglia;
                                //c.Z_Caso_Sistema__c = Sistema;
                                c.Articolo__c = Articolo;


                            }//if(aCon[0].Z_Stato_Cliente__c==Cost.cliAttivo)
                        } //if (!aCon.isEmpty())
                    }//if (cont.isEmpty())


                    else{
                        System.debug('*********************RAMONA else contact' );
                        c = new Case();
                        c.Z_Esigenza_Cliente__c = EsigenzaCliente;
                        c.Priority = Priorita;
                        c.Status = Stato;
                        c.Subject = email.subject;
                        c.Origin = Origine;
                        c.Z_Caso_Servizio__c = Servizio;
                        c.Z_Caso_Oggetto__c = Oggetto;
                        if(String.isNotBlank(sOwnerId)){c.OwnerId = sOwnerId;}
                        c.ContactId = cont[0].Id;
                        c.AccountId = cont[0].AccountId;
                        c.Z_Utente_Finale_Email__c = Mail;
                        c.Z_Caso_Rif_Cliente__c = Nome + ' ' + Cognome;
                        c.Z_Tkt_BestSeller__c = true;
                        c.Z_Tipologia__c = Tipologia;
                        c.Z_Categorizzazione__c = DescTipologia;
                        //c.Z_Caso_Famiglia__c = Famiglia;
                        //c.Z_Caso_Sistema__c = Sistema;
                        c.Articolo__c = Articolo;

                    } //else
                }//(lead.isEmpty())
                else{
                    //lead esiste
                    System.debug('*********************RAMONA else lead' );
                    c = new Case();
                    c.Z_Esigenza_Cliente__c = EsigenzaCliente;
                    c.Priority = Priorita;
                    c.Status = Stato;
                    c.Subject = email.subject;
                    c.Origin = Origine;
                    c.Z_Caso_Servizio__c = Servizio;
                    c.Z_Caso_Oggetto__c = Oggetto;
                    if(String.isNotBlank(sOwnerId)){c.OwnerId = sOwnerId;}
                    c.Z_Utente_Finale_Indirizzo__c = Indirizzo;
                    c.Z_Utente_Finale_Cap__c = Cap;
                    c.Z_Utente_Finale_Localita__c = Localita;
                    c.Z_Utente_Finale_Provincia__c = Provincia;
                    c.Z_Utente_Finale_Email__c = Mail;
                    c.Z_Utente_Finale_RagSoc__c = Nome + ' ' + Cognome;
                    c.Z_Tipologia__c = Tipologia;
                    c.Z_Categorizzazione__c = DescTipologia;
                    //c.Z_Caso_Famiglia__c = Famiglia;
                    //c.Z_Caso_Sistema__c = Sistema;
                    c.Articolo__c = Articolo;

                }//else

            }//else

            //**********************

            // Insert the new Case and it will be created and appended to the Case record
            //aggiunto controllo su insertcase, CRM-1065
            if (c != null && insertCase){
                system.debug('ALB - c: '+c);
                c.setOptions(dmo);
                insert c;


                if(!allegati.isempty()){
                    List<ContentVersion> listContVersion = new List<ContentVersion>();
                    List<ContentVersion> listConVersion4Doc = new List<ContentVersion>();
                    List<ContentDocumentLink> listConDocLink = new List<ContentDocumentLink>();
                    for (Messaging.InboundEmail.TextAttachment att : allegati) {
                        ContentVersion conVer = new ContentVersion();
                        conVer.ContentLocation = 'S'; // S specify this document is in SF, use E for external files
                        conVer.PathOnClient = att.fileName; // The files name, extension is very important here which will help the file in preview.
                        conVer.Title = att.fileName; // Display name of the files
                        conVer.VersionData = Blob.valueOf(att.body);
                        listContVersion.add(conVer);
                    }
                    if(!listContVersion.isEmpty()){
                        insert listContVersion;
                    }
                    List<Id> listConVerId = new List<Id>();
                    for(ContentVersion myCV : listContVersion){
                        listConVerId.add(myCV.Id);
                    }
                    if(!listConVerId.isEmpty()){
                        listConVersion4Doc = [SELECT Id,ContentDocumentId FROM ContentVersion WHERE Id IN:listConVerId];
                    }


                    for(ContentVersion myConVer: listConVersion4Doc){
                        ContentDocumentLink cDe = new ContentDocumentLink();
                        cDe.ContentDocumentId = myConVer.ContentDocumentId;
                        cDe.LinkedEntityId = c.Id; // you can use objectId,GroupId etc
                        cDe.ShareType = 'V'; // Inferred permission, checkout description of ContentDocumentLink object for more details
                        cDe.Visibility = 'AllUsers';
                        listConDocLink.add(cDe);
                        //insert cDe;
                    }

                    if(!listConDocLink.isEmpty()){
                        System.debug('BICS::dentro insert listConDocLink');
                        insert listConDocLink;

                        c.Z_Caso_Allegati__c = true;
                        update c;
                    }
                }


                if(!allbi.isempty()){
                    List<ContentVersion> listContVersionBin = new List<ContentVersion>();
                    List<ContentVersion> listConVersion4DocBin= new List<ContentVersion>();
                    List<ContentDocumentLink> listConDocLinkBin = new List<ContentDocumentLink>();
                    for (Messaging.InboundEmail.BinaryAttachment att : allbi){
                        ContentVersion conVer = new ContentVersion();
                        conVer.ContentLocation = 'S'; // S specify this document is in SF, use E for external files
                        conVer.PathOnClient = att.fileName; // The files name, extension is very important here which will help the file in preview.
                        conVer.Title = att.fileName; // Display name of the files
                        conVer.VersionData = att.body;
                        listContVersionBin.add(conVer);
                    }
                    if(!listContVersionBin.isEmpty()){insert listContVersionBin;}
                    List<Id> listConVerIdBin = new List<Id>();
                    for(ContentVersion myCV : listContVersionBin){listConVerIdBin.add(myCV.Id);}
                    if(!listConVerIdBin.isEmpty()){listConVersion4DocBin = [SELECT Id,ContentDocumentId FROM ContentVersion WHERE Id IN:listConVerIdBin];}

                    for(ContentVersion myConVer: listConVersion4DocBin){
                        ContentDocumentLink cDe = new ContentDocumentLink();
                        cDe.ContentDocumentId = myConVer.ContentDocumentId;
                        cDe.LinkedEntityId = c.Id; // you can use objectId,GroupId etc
                        cDe.ShareType = 'V'; // Inferred permission, checkout description of ContentDocumentLink object for more details
                        cDe.Visibility = 'AllUsers';
                        listConDocLinkBin.add(cDe);
                        //insert cDe;
                    }

                    if(!listConDocLinkBin.isEmpty()){insert listConDocLinkBin;c.Z_Caso_Allegati__c = true;update c;}
                }

            }

        }//if tkt estero
        System.debug('RAMONA New Case Object: ' + c);

        // Set the result to true, no need to send an email back to the user with an error messag
        result.success = true;

        // Return the result for the Force.com Email Service
        return result;
    }
}