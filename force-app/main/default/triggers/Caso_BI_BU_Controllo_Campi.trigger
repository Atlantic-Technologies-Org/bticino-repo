/*
 * Creato da : Ramona
 * Data: marzo 2010
 * Descrizione: Si recupera l'indirizzo email dell'Account,il titolare del cliente in caso sia seguito
 * Il nominativo principale, forza la titolarità del tkt al passaggio di stato "DaAssegnare" a "InCarico"
 * Scarica i movimenti del magazzino sul passaggio di stato da "Completo" a "Chiuso"
 *
 * Classi di test: Test_CallCenter
 */

trigger Caso_BI_BU_Controllo_Campi on Case  (before insert, before update) {

    //14/02/2012:Aborsani: aggiunta variabile runFatturazioneCC
    if (!VariabiliStatiche.runFatturazioneCC && !WFCAFGUtilities.stop && !TriggerUtilities.isDisableForUser()){




        Map<Id,Case> mapOld = Trigger.oldMap;
        Case oldTkt;

        String errRagSocUtenteFinale = 'Ragione Sociale cliente o Utente Finale obbligatoria';
        Casi__c casiCost = Casi__c.getInstance();
        Id currUserId = UserInfo.getUserId();

        Map<id,List<Case>> mapIdAccTkt = new Map<id,List<Case>>();

        //Mappa relativa ai tkt dove è specificato l'account anziché il contatto.
        //Contiene come chiave gli account associati ai ticket
        Map<id,List<Case>> mapIdAccNoContactTkt = new Map<id,List<Case>>();

        //Mappa per la gestione delle giacenze delle movimentazioni
        Map<Id,Case> mapAggGiacMag = new Map<Id,Case>();

        //ftrapani 20192101
        List<RecordType> recordTypeList = [SELECT Id, Name FROM RecordType WHERE SobjectType = 'Case'];
        Map<Id,String> rtMap = new Map<Id,String>();
        for(RecordType rp: recordTypeList){
            rtMap.put(rp.Id,rp.Name);
        }


        for(Case tkt: Trigger.new){

            //
            // Verifica che i campi obbligatori siano compilati
            // Obbligatorietà campo Account o Ragione Sociale Utente Finale
            //
            //ftrapani 20192101
            String rtName = '';
            if(tkt.RecordTypeId!=null)
                rtName = rtMap.get(tkt.RecordTypeId);

//            System.debug('rtName ' + rtName + ' RecordTypeId ' + tkt.RecordTypeId + ' ' + tkt.Id);

            if(rtName!='TicketBO' && rtName!='Ticket BO Revisione' && !TriggerUtilities.isDisableOggettoZed() /*&& rtName!='Caso_TipoRecord_GestioneTkt'*/){ //ftrapani 20192101 / 20022020 : commentato RT Caso_TipoRecord_GestioneTkt per problemi con chiusura case da FO


                if(tkt.AccountId == null && tkt.Z_Utente_Finale_RagSoc__c == null &&
                   tkt.Z_RagSoc_Account__c == null){

                    tkt.AccountId.addError(errRagSocUtenteFinale);
                    tkt.Z_Utente_Finale_RagSoc__c.addError(errRagSocUtenteFinale);
                    //Ramona 23/11/2011
                    tkt.Z_RagSoc_Account__c.addError(errRagSocUtenteFinale);
                } //if(tkt.AccountId == null &&

                //
                // Verifico i passaggi di stato e gli oggetti assegnati:
                // Se Stato = Da Assegnare --> Oggetto tkt = ZED
                // Se Stato = In Carico  o Chiuso --> Oggetto tkt <> da ZED
                //
                if(tkt.Status == 'Da Assegnare'&& (tkt.Z_Caso_Oggetto__c==null || (tkt.Z_Caso_Oggetto__c!=null && !tkt.Z_Caso_Oggetto__c.contains('ZED')))){
                    //18/09/2020DG tkt.Z_Caso_Oggetto__c.addError('E\' possibile Assegnare un tkt solo se ha un oggetto uguale da \'ZED\' ');
                }

                if(tkt.Status == 'In Carico' && tkt.Z_Caso_Oggetto__c!=null && tkt.Z_Caso_Oggetto__c.contains('ZED') && LockTicket.varInCarico)
                {
                    tkt.Z_Caso_Oggetto__c.addError('E\' possibile mettere In Carico un tkt solo se ha un oggetto diverso da \'ZED\'');
                    //Boolean varInCarico = true;

                }                    
            }
            //Ramona: 21/07/2017
            // iNSERITO ALL'INTERONO DELL'IF PRECEDENTE CAPIRE
            /*if(tkt.Status == 'In Carico' && tkt.Z_Caso_Oggetto__c!=null && tkt.Z_Caso_Oggetto__c.contains('ZED') && LockTicket.varInCarico)
            {
                tkt.Z_Caso_Oggetto__c.addError('E\' possibile mettere In Carico un tkt solo se ha un oggetto diverso da \'ZED\'');
                //Boolean varInCarico = true;

            }*/

            //Ramona: 21/03/2011
            if(tkt.Status == 'Chiuso' && tkt.Z_Caso_Oggetto__c!=null && tkt.Z_Caso_Oggetto__c.contains('ZED') && !TriggerUtilities.isDisableOggettoZed())
                tkt.Z_Caso_Oggetto__c.addError('E\' possibile Chiudere un tkt solo se ha un oggetto diverso da \'ZED\'');


            // Ramona:23/11/2011
            // Controllo il campo Ragione Sociale (Z_RagSoc_Account__c).
            // Se è popolato controllo se lo stato è diverso da "Da Assegnare"
            // e in questo caso segnalo errore perchè l'unico stato concesso è quello.
            //
            if(tkt.Status <> 'Da Assegnare' && tkt.Z_RagSoc_Account__c <> null)
                tkt.Status.addError('E\' possibile cambiare stato solo dopo aver effettuato la ricerca del cliente');

            if (tkt.AccountId <> null)
                if(!mapIdAccTkt.containsKey(tkt.AccountId))
                    mapIdAccTkt.put(tkt.AccountId,new List<Case>{tkt});
                else
                    mapIdAccTkt.get(tkt.AccountId).add(tkt);


            // Recupero il NOMINATIVO principale del Cliente a BIC e lo forzo nel tkt
            if (tkt.ContactId == null && tkt.AccountId <> null )
                if(!mapIdAccNoContactTkt.containsKey(tkt.AccountId))
                    mapIdAccNoContactTkt.put(tkt.AccountId,new List<Case>{tkt});
                else
                    mapIdAccNoContactTkt.get(tkt.AccountId).add(tkt);

            //Cambio titolarità tkt nel caso di passaggio di stato "In Carico"
            //viene forzato l'utente che esegue il cambio di stato
            //Ramona 21/03/2011 se il tkt viene chiuso forzo l'operatore che esegue l'operazione
            //altrimenti di default assegna la coda legata all'oggetto.
            //Alberto 21.04.2011: gli utenti DSI non cambiano la titolarità del tkt
            // Escudo 20/02/2017 se il ticket è già chiuso non viene riassegnato


//MARINELLI COMMENTATO
/*
            if(!casiCost.BloccaCambioTitolare__c && (tkt.Status == Cost.Caso_Status_InCarico || tkt.Status == Cost.Caso_Status_Chiuso)){

                //05/05/2017:ABorsani: commentata versione precedente
                //tkt.OwnerId = currUserId;

                if(Trigger.isInsert && !tkt.OwnerFromFlow__c)
                    tkt.OwnerId = currUserId;

                //05/05/2017:ABorsani: quando il ticket NON era chiuso, si forza l'utente in essere come titolare
                //18/07/2017:ABorsani: commentato e sostituito in quanto non più valido per lo stato in carico:
                //                      l'assegnazione avviene solo al cambio di stato
                //if(Trigger.isUpdate && mapOld.get(tkt.Id).Status!=Cost.Caso_Status_Chiuso)
                //  tkt.OwnerId = currUserId;
                if(Trigger.isUpdate && ((tkt.Status == Cost.Caso_Status_InCarico && mapOld.get(tkt.Id).Status!=Cost.Caso_Status_InCarico) ||
                                        (tkt.Status == Cost.Caso_Status_Chiuso && mapOld.get(tkt.Id).Status!=Cost.Caso_Status_Chiuso)))
                    tkt.OwnerId = currUserId;

            } //if(!casiCost.BloccaCambioTitolare__c
*/
            //Se lo stato è "Completo" e il tkt viene messo nello stato di "Chiuso"
            //scarico la Doc Tecnica impegnata
            //VariabiliStatiche.runAggMagazzino = variabile statica per evitare
            //che la classe venga chiamata due volte
            if (!Trigger.isInsert){
                oldTkt = mapOld.get(tkt.Id);
                if(oldTkt.Status == 'Completo' && tkt.Status == 'Chiuso' && !VariabiliStatiche.runAggMagazzino)
                    mapAggGiacMag.put(tkt.Id,tkt);
            } //if (!Trigger.isInsert)

        } //for(Case tkt: Trigger.new)

        //Verifico se ci siano dei tkt con accountId<>null
        if(!mapIdAccTkt.isEmpty()){

            Map<Id,Account> mapAccount = new Map<Id,Account>([select Z_Posta_Elettronica__c, OwnerId
                                                              from Account
                                                              where id = :mapIdAccTkt.keySet()]);

            Account tmpAcc;
            Map<Id,List<Id>> mapOwnerIdAcc = new Map<Id,List<Id>>();
            for(Id idAcc: mapIdAccTkt.keySet()){

                tmpAcc = mapAccount.get(idAcc);

                if(!mapOwnerIdAcc.containsKey(tmpAcc.OwnerId))
                    mapOwnerIdAcc.put(tmpAcc.OwnerId, new List<Id>{idAcc});
                else
                    mapOwnerIdAcc.get(tmpAcc.OwnerId).add(idAcc);

                //Scorro i tkt legati all'account
                for(Case tkt: mapIdAccTkt.get(idAcc))
                    // Assegno l'indirizzo Email dell'Account
                    tkt.Z_Account_Email__c          = tmpAcc.Z_Posta_Elettronica__c;

            } //for(Id idAcc: mapIdAccTkt.keySet())

            // Imposta il titolare del cliente.
            // Se il titolare del cliente è un RM (Ovvero, se il cliente appartiene
            // alla Region)o è dimissionario o è attivo non viene valorizzato il titolare.

            // Ricavo il Ruolo, il flag Dimissionario, il flag Attivo dei titolari dei clienti selezionati
            for(User us:[select FirstName, LastName, UserRole.Name, Z_Dimissionario__c, IsActive
                         from User
                         where id in :mapOwnerIdAcc.keySet()]){

                // se il titolare non è un RM, non è Dimissionario ed è attivo
                //15/06/18 EScudo: changed RM_STARTS_WITH for new role hierarchy
                //if ((String.isNotBlank(us.UserRole.Name) && us.UserRole.Name.startsWith(Cost.RM_STARTS_WITH) == true)
                if ((String.isNotBlank(us.UserRole.Name) && us.UserRole.Name.startsWith(Cost.RV_STARTS_WITH) == true)
                        || us.Z_Dimissionario__c == true || us.IsActive == false)

                    //Recupero gli account legati al titolare
                    for(id idAcc: mapOwnerIdAcc.get(us.Id))
                        //Scorro i tkt legati all'account
                        for(Case tkt: mapIdAccTkt.get(idAcc))
                           tkt.Z_Account_FTC_Titolare__c = null ;

                else

                    //Recupero gli account legati al titolare
                    for(id idAcc: mapOwnerIdAcc.get(us.Id))
                        //Scorro i tkt legati all'account
                        for(Case tkt: mapIdAccTkt.get(idAcc))
                           tkt.Z_Account_FTC_Titolare__c = us.FirstName + ' ' + us.LastName ;

            } //for(User us:

        } //if(!mapIdAccTkt.isEmpty())

        //Verifico se ci siano dei tkt con kt.ContactId == null e tkt.AccountId <> null
        if(!mapIdAccNoContactTkt.isEmpty()){

            String contactId;

            //Recupero i nominativi principali per ogni account
            for(Account acc: [select id, (select id from Contacts where Z_Nominativo_Principale__c = true limit 1)
                              from Account
                              where id in:mapIdAccNoContactTkt.keySet()]){

                if(acc.contacts.isEmpty())
                    // Se non esiste il NOMINATIVO TITOLARE forzo il valore nullo
                    for(Case tkt: mapIdAccNoContactTkt.get(acc.Id))
                        tkt.contactId = null;
                else{
                    //Trovato almeno un contatto principale: considero il primo

                    contactId = acc.contacts[0].Id;
                    for(Case tkt: mapIdAccNoContactTkt.get(acc.Id))
                        tkt.contactId = contactId;

                } //else di if(acc.contacts.isEmpty())

            } //for(Account acc:

        } //if(!mapIdAccNoContactTkt.isEmpty())


        //Verifico se ci sono tkt di movimentazione doc da chiudere
     /* Ramona 01/12/2015 - non serve più la gestione magazzino
        if(!mapAggGiacMag.isEmpty())
            //Gestione massiva giacenza magazzino
             AggGiacenzaMag.AggMag1(mapAggGiacMag); */

   /*   //27/03/2012:ABorsani: commentata versione precedente per gestione massiva

        Case caso  = Trigger.new[0];

        //
        // Verifica che i campi obbligatori siano compilati
        // Obbligatorietà campo Account o Ragione Sociale Utente Finale
        //
        if(caso.AccountId == null && caso.Z_Utente_Finale_RagSoc__c == null && caso.Z_RagSoc_Account__c == null)
        {
            caso.AccountId.addError('Ragione Sociale cliente o Utente Finale obbligatoria');
            caso.Z_Utente_Finale_RagSoc__c.addError('Ragione Sociale cliente o Utente Finale obbligatoria');
            //Ramona 23/11/2011
            caso.Z_RagSoc_Account__c.addError('Ragione Sociale Cliente o Utente Finale obbligatoria');

        }

         //
         // Verifico i passaggi di stato e gli oggetti assegnati:
         // Se Stato = Da Assegnare --> Oggetto tkt = ZED
         // Se Stato = In Carico  o Chiuso --> Oggetto tkt <> da ZED
         //
         if(caso.Status == 'Da Assegnare'&& !caso.Z_Caso_Oggetto__c.contains('ZED'))
           {
             caso.Z_Caso_Oggetto__c.addError('E\' possibile Assegnare un tkt solo se ha un oggetto uguale da \'ZED\' ');
           }

         //Ramona: 21/03/2011
         if(caso.Status == 'Chiuso' && caso.Z_Caso_Oggetto__c.contains('ZED'))
           {
             caso.Z_Caso_Oggetto__c.addError('E\' possibile Chiudere un tkt solo se ha un oggetto diverso da \'ZED\'');
           }

          // Ramona:23/11/2011
          // Controllo il campo Ragione Sociale (Z_RagSoc_Account__c).
          // Se è popolato controllo se lo stato è diverso da "Da Assegnare"
          // e in questo caso segnalo errore perchè l'unico stato concesso è quello.
          //
         if(caso.Status <> 'Da Assegnare' && caso.Z_RagSoc_Account__c <> null)
           {
             caso.Status.addError('E\' possibile cambiare stato solo dopo aver effettuato la ricerca del cliente');
           }


        if (caso.AccountId <> null ){

            // Assegno l'indirizzo Email dell'Account
            caso.Z_Account_Email__c = [ select Z_Posta_Elettronica__c
                                      from account
                                      where id = :caso.AccountId limit 1 ].Z_Posta_Elettronica__c;

             // Imposta il titolare del cliente.
             // Se il titolare del cliente è un RM (Ovvero, se il cliente appartiene
             // alla Region)o è dimissionario o è attivo non viene valorizzato il titolare.
             //

            // Assegno il venditore associato al cliente coinvolto
            caso.Z_Account_FTC_Titolare__c = [ select OwnerId
                                          from account
                                          where id = :caso.AccountId
                                      limit 1 ].OwnerId;

            // Ricavo il Ruolo, il flag Dimissionario, il flag Attivo del titolare del cliente
            // selezionato
            User u = [ select FirstName, LastName, UserRole.Name, Z_Dimissionario__c, IsActive
                       from User
                       where id = :caso.Z_Account_FTC_Titolare__c ];

            // se il titolare non è un RM, non è Dimissionario ed è attivo
            if ( u.UserRole.Name.startsWith(Cost.RM_STARTS_WITH) == true
                    || u.Z_Dimissionario__c == true
                    || u.IsActive == false)

            {
                    caso.Z_Account_FTC_Titolare__c = null ;
            }
             else
            {
                    caso.Z_Account_FTC_Titolare__c = u.FirstName + ' ' + u.LastName ;
            }
         }

          // Recupero il NOMINATIVO principale del Cliente a BIC e lo forzo nel tkt
          if ( caso.ContactId == null && caso.AccountId <> null )
          {
          //system.debug ('%%% Sono nel trigger Caso_BI_BU_Email_Account');
              try
              {
                caso.ContactId = [ select Id
                             from Contact
                             where AccountId = :caso.AccountId and Z_Nominativo_Principale__c = true limit 1].Id;
              }
              catch (Exception e) {
              // Se non esiste il NOMINATIVO TITOLARE forzo il valore nullo
              caso.ContactId = null ;
              }
          }

            //Cambio titolarità tkt nel caso di passaggio di stato "In Carico"
            //viene forzato l'utente che esegue il cambio di stato
            //Ramona 21/03/2011 se il tkt viene chiuso forzo l'operatore che esegue l'operazione
            //altrimenti di default assegna la coda legata all'oggetto.
            //Alberto 21.04.2011: gli utenti DSI non cambiano la titolarità del tkt
            Casi__c cCost = Casi__c.getInstance();
            if(!cCost.BloccaCambioTitolare__c) {
                if(caso.Status == 'In Carico' || caso.Status == 'Chiuso' )
                {
                 //caso.Z_Caso_Oggetto__c.addError('errore oggetto');
                 caso.OwnerId = UserInfo.getUserId();
                }
                ////{
                ////  caso.OwnerId = UserInfo.getUserId();
                ////}
            }

            //Se lo stato è "Completo" e il tkt viene messo nello stato di "Chiuso"
            //scarico la Doc Tecnica impegnata
            //VariabiliStatiche.runAggMagazzino = variabile statica per evitare
            //che la classe venga chiamata due volte
            if (!Trigger.isInsert)
            {
                Case casoOld  = Trigger.Old[0];
                if(casoOld.Status == 'Completo' && caso.Status == 'Chiuso'&& !VariabiliStatiche.runAggMagazzino)
                {
                    //20/03/2012:ABorsani: gestione massiva giacenza magazzino
                    //AggGiacenzaMag.AggMag1(caso.Id);
                    AggGiacenzaMag.AggMag1(new Map<Id,Case>{caso.Id=>caso});
                }
            }
     */
    }
}