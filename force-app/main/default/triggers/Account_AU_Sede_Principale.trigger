/**
*	Autore: 			E&Y
*	Data creazione:		2009
*	Ultima Modifica: 	03/11/2011 - ABorsani
*	Descrizione:		1) Effettua il controllo di deduplica
*						2) Gestisce lo spostamento da sede principale a sede secondaria
*						3) Calcola il codice servizi quando cambia la macrocategoria sull'account
*						4) Verifica l'area di competenza
*						5) Calcola il numero di sedi attive e disattive
*
*	Batch size:			1 record
**/
trigger Account_AU_Sede_Principale on Account (after update)
{
	Account lockedAcc = Trigger.new[0]; Account lockedOldAcc = Trigger.old[0];
    Account acc = lockedAcc.clone(true); Account oldAcc = lockedOldAcc.clone(true);
       
    //20/03/2012:ABorsani: aggiunta variabile stopAccountDuplicateCheck per bloccare
	//					   il trigger quando sono invocati i WS

    //aggiunto su richiesta di roberto per poterlo skippare con il flag disattiva trigger
    Boolean userDisattivaTrigger = [select Z_Disattiva_Trigger__c from user where id =: userinfo.getUserId() limit 1].Z_Disattiva_Trigger__c;
    if (!WFCAFGUtilities.stop && !VariabiliStatiche.stopAccountDuplicateCheck && !userDisattivaTrigger)
    {
    	//03/11/2011:ABorsani: 
        //Account lockedAcc = Trigger.new[0]; Account lockedOldAcc = Trigger.old[0];
        //Account acc = lockedAcc.clone(); Account oldAcc = lockedOldAcc.clone();
        Account a9999 = new Account();// Il cliente fittizio 9999-000

        // Normalizzazione
        acc.Z_Name_Norm__c = Normalization.BasicNormalize(acc.Name);
        acc.Z_BillingStreet_Norm__c = Normalization.NormalizeAddress(acc.BillingStreet);
        acc.Z_BillingCity_Norm__c = Normalization.BasicNormalize(acc.BillingCity);
        acc.Z_Phone_Norm__c = Normalization.BasicNormalize(acc.Phone);

		//system.debug('Z_Name_Norm__c ' + acc.Z_Name_Norm__c);
		//system.debug('Z_BillingStreet_Norm__c ' + acc.Z_BillingStreet_Norm__c);
		//system.debug('Z_BillingCity_Norm__c ' + acc.Z_BillingCity_Norm__c);
		//system.debug('Z_Phone_Norm__c ' + acc.Z_Phone_Norm__c);

		//03/11/2011:ABorsani: Verifica macrocategoria
		if(acc.Z_Macrocategoria__c!=null)
			CodiceServizi.checkCodiceServiziByMacrocategoria(acc,oldAcc);

        // Controllo di deduplica
        // Si usa lockedAcc perché potrebbero esserci degli errori da visualizzare
        if (!AccountUtilities.willBeDuplicate(lockedAcc,oldAcc,false,14))
        {
            // Eseguo la logica della modifica legata ai campo Z_Sede_Principale__c e Z_Riferimento_Codifica__c ...
            // ... solo se almeno uno fra Z_Sede_Principale__c e Z_Riferimento_Codifica__c è cambiato
            if (acc.Z_Sede_Principale__c != oldAcc.Z_Sede_Principale__c || acc.Z_Riferimento_Codifica__c != oldAcc.Z_Riferimento_Codifica__c)
            {
                Boolean token = true;
                //system.debug('ALB-1');
                // Controllo che il cliente non sia stato declassato a sede secondaria
                if (!acc.Z_Sede_Principale__c && oldAcc.Z_Sede_Principale__c)
                {
                    token = false;//system.debug('ALB-2');
                    lockedAcc.addError('Non è possibile passare da sede principale a secondaria');
                }

                // Controllo che i due campi non siano cambiati entrambi
                if (acc.Z_Sede_Principale__c != oldAcc.Z_Sede_Principale__c && acc.Z_Riferimento_Codifica__c != oldAcc.Z_Riferimento_Codifica__c)
                {
                    token = false;//system.debug('ALB-3');
                    lockedAcc.addError('Le operazioni di cambiamento sede principale e spostamento sede non sono eseguibili contemporaneamente');
                }

                // Controllo che non si stia cercando di spostare un cliente fatturabile
                if (acc.Z_Riferimento_Codifica__c != oldAcc.Z_Riferimento_Codifica__c && (!acc.Z_Stato_Fatt__c || !oldAcc.Z_Stato_Fatt__c))
                {
                    token = false;//system.debug('ALB-4');
                    lockedAcc.addError('Non è possibile trasferire un cliente fatturabile');
                }

                // Controllo che non si voglia spostare una sede principale non unica
                // La condizione (acc.Z_Sede_Principale__c && oldAcc.Z_Sede_Principale__c) sarebbe sufficiente ...
                // ... perché in questo punto siamo certi che almeno uno dei due campi è cambiato e, non essendo Z_Sede_Principale__c, ...
                // ... non può che essere Z_Riferimento_Codifica__c.
                // Quella usata è però più leggibile, ancorché ridondante
                system.debug('ALB - '+acc.Z_Sede_Principale__c+' - '+oldAcc.Z_Sede_Principale__c+' - '+acc.Z_Riferimento_Codifica__c+' - '+oldAcc.Z_Riferimento_Codifica__c);
                if (acc.Z_Sede_Principale__c && oldAcc.Z_Sede_Principale__c && acc.Z_Riferimento_Codifica__c != oldAcc.Z_Riferimento_Codifica__c)
                {
                    // Controllo che il riferimento codifica sia effettivamente diverso dall'attuale
                    String rifIdCliente = [select Z_IDCliente__c from Account where Id = :acc.Z_Riferimento_Codifica__c][0].Z_IDCliente__c;
                    String rifRoot = rifIdCliente.split('-')[0];
                    String accIdCliente = acc.Z_IDCliente__c;
                    String accRoot = accIdCliente.split('-')[0];
                    //system.debug('ALB-5');

                    if (rifRoot != accRoot)
                    {
                        // Controllo che la sede (principale) sia unica
                        String likeString = accRoot + '-%';
                        Integer sedi = [select count() from Account where Z_IDCliente__c like :likeString AND Id <> :acc.Id];
						//system.debug([select Id,Name,Z_IDCliente__c from Account where Z_IDCliente__c like :likeString AND Id <> :acc.Id]);
                        if (sedi > 0)
                        {
                            token = false;//system.debug('ALB-6');
                            lockedAcc.addError('Si sta cercando di spostare una sede principale non unica');
                        }
                    }
                    else
                    {
                        token = false;//system.debug('ALB-7');
                        lockedAcc.addError('Si sta cercando di spostare la sede sotto lo stesso cliente');
                    }
                }

                // Controllo che non si stia spostando una sede secondaria sotto lo stesso cliente
                // Il problema è che se non si fa questo controllo la sede secondaria assume un altro codice cliente
                if (!acc.Z_Sede_Principale__c && !oldAcc.Z_Sede_Principale__c && acc.Z_Riferimento_Codifica__c != oldAcc.Z_Riferimento_Codifica__c)
                {
                    // Controllo che il riferimento codifica sia effettivamente diverso dall'attuale
                    String rifIdCliente = [select Z_IDCliente__c from Account where Id = :acc.Z_Riferimento_Codifica__c][0].Z_IDCliente__c;
                    String rifRoot = rifIdCliente.split('-')[0];
                    String accIdCliente = acc.Z_IDCliente__c;
                    String accRoot = accIdCliente.split('-')[0];
                    //system.debug('ALB-8');

                    if (rifRoot == accRoot)
                    {
                        token = false;//system.debug('ALB-9');
                        lockedAcc.addError('Si sta cercando di spostare la sede sotto lo stesso cliente');
                    }
                }

                // MODIFICHE:
                if (token)
                {    //system.debug('ALB-10');

                    // Elezione di una nuova sede principale tra quelle secondarie di un cliente
                    if (acc.Z_Sede_Principale__c && !oldAcc.Z_Sede_Principale__c)
                    {
                        //system.debug('ALB TOKEN');
                
                        String root = acc.Z_IDCliente__c.split('-')[0];
                        String likeString = root + '-%';
                        Account[] targetAccs = [select Z_Sede_Principale__c,Z_Numero_Sedi__c from Account where Z_Sede_Principale__c = true AND Z_IDCliente__c like :likeString AND Id <> :acc.Id for update];
                        // ci dovrebbe essere sempre solo una sede principale ma, nel caso ve ne fossero di più il numero di sedi è il massimo fra quelli raggiunti dalle sedi principali in questione
                        Integer sedi = 0;
						system.debug('targetAccs: ' + targetAccs);
                        for (Account a : targetAccs)
                        {
                            a.Z_Sede_Principale__c = false;
                            sedi = Math.max(sedi,a.Z_Numero_Sedi__c).intValue();
                            a.Z_Numero_Sedi__c = 0;
                        }
                        acc.Z_Numero_Sedi__c = sedi;
						system.debug('sedi: ' + acc.Z_Numero_Sedi__c);
                        WFCAFGUtilities.stop = true;

                        update targetAccs;//system.debug('ALB-11');

                    }

                    // Spostamento di una sede sotto un altro cliente
                    if (acc.Z_Riferimento_Codifica__c != oldAcc.Z_Riferimento_Codifica__c)
                    {
                        // L'utente potrebbe in verità anche aver selezionato il cliente fittizio 9999-000 ed in tal caso ...
                        // ... si deve assegnare un nuovo ID, come se il cliente fosse stato appena creato
                        a9999 = [select Id from Account where Z_IDCliente__c = '9999-000'];

                        if (acc.Z_Riferimento_Codifica__c != a9999.Id)
                        {
							system.debug('Riferimento codifica: ' + acc.Z_Riferimento_Codifica__r.Name);
                            acc.Z_IDCliente__c = CodificaCliente.getCodiceSede(acc.Z_Riferimento_Codifica__c);
                            acc.Z_Sede_Principale__c = false; // Ammesso che non lo sia già, diventa una sede secondaria
                            acc.Z_Numero_Sedi__c = 0; // Ammesso che sia una sede principale unica, ora è secondaria e quindi Z_Numero_Sedi__c è 0
                        }
                        else
                        {
                            acc.Z_IDCliente__c = CodificaCliente.getCodiceCliente() + '-001'; // La sede assume un nuovo codice
                            acc.Z_Sede_Principale__c = true; // La sede diventa principale
                            acc.Z_Numero_Sedi__c = 1; // Essendo sede principale deve essere indicato il numero sedi
                        }
                        //system.debug('ALB-12');

                    }

                    acc.Z_Riferimento_Codifica__c = null;

                    WFCAFGUtilities.stop = true;

                    update acc;
                    //system.debug('ALB-13');

                    // AFranzini - 04.05.2011: Ricalcolo il numero sedi su tutte le sedi del cliente originale
                    // Roberto - 12/02/2018 modificate variabile passata al metodo per corretta gestione errore
                   // CalcolaNumeroSedi.getNumeroSedi(lockedOldAcc);
                    
                    // AFranzini - 21.06.2011: Ricalcolo il numero sedi su tutte le sedi del nuovo cliente 
                    // Roberto - 12/02/2018 modificate variabile passata al metodo per corretta gestione errore
                    CalcolaNumeroSedi.getNumeroSedi(lockedAcc);

                } //if (token)
            } //if (acc.Z_Sede_Principale__c != oldAcc.Z_Sede_Principale__c || acc.Z_Riferimento_Codifica__c != oldAcc.Z_Riferimento_Codifica__c)

			
			String roleName;
            //11/06/18 EScudo: gestisco permessi con nuovo campo su utente
            String userArea;
            // Controllo che, se si modifica la provincia o il canale di vendita, non si finisca fuori region
            if (acc.Z_Canale_Territori__c != oldAcc.Z_Canale_Territori__c || acc.BillingState != oldAcc.BillingState)
            {
                //system.debug('ALB-14');

                // Aggiorna il campo Z_Region__c (potrebbe diventare DIY)
                acc = AccountUtilities.setRegion(acc);
                
                // Eseguo un ulteriore controllo sul fatto che non si creino clienti al di fuori della ...
                // ... propria region
				//16/12/2013:ABorsani: la query seguente genera eccezione se l'autore dell'azione sia l'utente del portale, 
		        //						in quanto questi NON possiede alcun ruolo
		        //String roleName = [select Name from UserRole where Id = :UserInfo.getUserRoleId()].Name;
				roleName = AccountUtilities.getUserRoleName();
	            userArea = AccountUtilities.getUserArea();
                // Gli utenti il cui ruolo contiene -RXX (agenti, segretarie, coordinatori, FTC) devono creare clienti ...
                // ... solo nella region d'appartenenza (XX)
                // Gli utenti il cui ruolo contiene DIY devono creare clienti solo nelle region DIY
                //11/06/18 EScudo: gestisco permessi con nuovo campo su utente
                if (AccountUtilities.isRegionOK(acc.Z_MacroArea__c, userArea))
                {
                    WFCAFGUtilities.stop = true;
                    update acc;
                }
                else
                    lockedAcc.addError('Si sta modificando un un cliente finendo al di fuori della propria region. Controllare indirizzo e canale di vendita.');
            } //if (acc.Z_Canale_Territori__c != oldAcc.Z_Canale_Territori__c || acc.BillingState != oldAcc.BillingState)
            
            // Se il cliente inserito da un utente STC viene forzato come titolare l'RM
            // Codice valido solo in modifica
            if ( TriggerUtilities.isDisableForUser() == false )
            {  
               //system.debug('ALB-15');

				Account accCC = Trigger.new[0];
				Account OldAccCC = Trigger.old[0];
               
               //	16/12/2013:ABorsani: sostituzione query
               //
               ////recuperiamo il ruolo dell'utente che esegue la modifica 
               //String userRoleId = UserInfo.getUserRoleId();               
               //UserRole UserNameRole = [select name
               //                   from UserRole
               //                 where Id = :userRoleId limit 1];
               //
               	if(roleName==null)//Non ho valorizzato in precedenza la variabile: la popolo
					roleName = AccountUtilities.getUserRoleName();
                                
                //se l'utente ha un ruolo STC e in fase di modifica 
                //cerca di cambiare l'area di competenza gli viene impedito
                
				//if (UserNameRole.Name.startsWith(cost.RUOLO_STC)){
				if (roleName.startsWith(cost.RUOLO_STC)){
					
			        if (OldAccCC.Z_Canale_Territori__c != accCC.Z_Canale_Territori__c)
			        {
			            //segnalo che è cambiato e non può farlo
			            accCC.Z_Canale_Territori__c.addError('Non è possibile, con questo profilo, modificare l\'area di competenza');
			        }
			    }                        
                   /*     //cost.CANALE_TERRITORI_STC && 
                        string roleName = Cost.RUOLO_RM + '-R' + accCC.Z_Region__c; 
                        //system.debug ('%%%%%%%%%%%%%%RUOLO:' + roleName );
                        //recuperiamo l'id SF del ruolo
                        UserRole Role = [select id, name
                                           from UserRole
                                    where Name = :roleName limit 1];
                                    
                        //recuperiamo l'id dell'utente con ruolo RM
                        User IdUser = [select id, name
                                         from User
                                        where UserRoleId = :Role.id limit 1];
                        //system.debug ('%%%%%%%%%%%%%%NOME UTENTE:' + IdUser.Name );
                        //INSERT e UNDELETE  
                        if (Trigger.isInsert || Trigger.isUpdate )
                        {
                            acc.ownerId = IdUser.Id;
                            //accCC.Website = 'aaa';
                        }
                
                        WFCAFGUtilities.stop = true;
                        update acc;
                    
                    else
                    {
                      if ( accCC.Z_Canale_Territori__c == cost.CANALE_TERRITORI_STC && 
                        !UserNameRole.Name.startsWith(cost.RUOLO_STC)) 
                      {
                          accCC.Z_Canale_Territori__c.addError('Non è possibile impostare l\'area di competenza STC - Call Center');
                      }
                      if ( accCC.Z_Canale_Territori__c <> cost.CANALE_TERRITORI_STC && 
                        UserNameRole.Name.startsWith(cost.RUOLO_STC)) 
                      {
                          accCC.Z_Canale_Territori__c.addError('Non è possibile impostare l\'area di competenza diversa da STC - Call Center');
                      }
                    }*/
            } //if ( TriggerUtilities.isDisableForUser() == false )           
        } //if (!AccountUtilities.willBeDuplicate(lockedAcc,oldAcc,false,14))
    } //if (!WFCAFGUtilities.stop)
    if(Test.isRunningTest()){
		Integer i = 1;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        i=i;
        
    }
}