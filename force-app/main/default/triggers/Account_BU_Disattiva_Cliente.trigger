/**
*	Autore:			DSI BTicino
*	Data creazione:	16/12/2010
*	Descrizione:	Esegue dei controlli durante la disattivazione del cliente
*
*	Copertura:		Test_Account, Test_Account_New, Test_Contact
*
*/
trigger Account_BU_Disattiva_Cliente on Account (before update) {

    // 08.05.2012:AFranzini - Se sto cambiando il Parco Clienti rendo inattivo il trigger
    system.debug('Account_BU_Disattiva_Cliente::start1');
    if(gestioneParcoUtenti.isRunParcoClienti()) return;
    system.debug('Account_BU_Disattiva_Cliente::start2');
    if (!WFCAFGUtilities.stop && !TriggerUtilities.isDisableForUser() )
    {
        // E' possibile disattivare solo clienti non fatturabili (vedi regola di convalida)
        Account acc = Trigger.new[0];
        Account accOld = Trigger.old[0];
        String ruolo;
         system.debug('Account_BU_Disattiva_Cliente::start3 ' + acc.Z_Stato_Cliente__c + ' ' + accOld.Z_Stato_Cliente__c);
        // DISATTIVO il cliente
        if (acc.Z_Stato_Cliente__c == Cost.cliNonAttivo && accOld.Z_Stato_Cliente__c == Cost.cliAttivo) {

            // Alberto:16.10.2013
            // *** Modifica per correggere esecuzione trigger ***
            // Disattivo il trigger Account_BU_Cambio_Titolare_in_disattivazione portando qui le operazioni

            //Roberto 20/10/2015 per gestione clienti DIY
            /*06/11/18: EScudo, commented and replaced for new hierarchy
            utility__c utcs = utility__c.getinstance();

            if (utcs.Region_diy__c <> null) {
            	set<String> setregdy = new set<String>();
            	for (string reg : utcs.region_diy__c.split(',')) {
            		setregdy.add(reg.trim().tolowercase());
            	}

            	if (acc.Z_Region__c <> null)  {
            		String zreg = acc.Z_Region__c.tolowercase();
            		if ( setregdy.contains(zreg) ) {
            			ruolo = cost.RUOLO_DIY;
            		}
            	}
            }
            */
            if(AccountUtilities.isDyiChild(acc.Z_MacroArea__c))
                ruolo = cost.RUOLO_DIY;
            // 06/11/18: EScudo: Se il ruolo non è DIY allora cerco il ruolo dell'RVM di area
            if (string.isblank(ruolo) )
            	ruolo = cost.RUOLO_RVM+'-'+acc.Z_MacroArea__c;

            UserRole uRo = new UserRole();
            List<UserRole> lur = [Select Name, Id
            						From UserRole
            						Where Name = :ruolo];
            system.debug('H2O - RUOLO ' + lur );
            if(!lur.isEmpty()) {
                for(UserRole ur : lur) {
                    uRo.Id = ur.Id;
                    break;
                }
            }
            if(uRo != null) {
                User uRM = new User();
                List<User> lus = [Select UserRoleId, Name, Id
                					From User
                					Where UserRoleId = :uRo.Id and
                							isActive = true ];
                if(!lus.isEmpty()) {
                    for(User u : lus) {
                        uRM.Id = u.Id;
                        break;
                    }

                    // Aggiorno i Nominativi corrispondenti
                    List<Contact> lnom = [Select Id, Z_Titolare_Non_Attivo__c, Z_Stato_Nominativo__c, OwnerId
                    						from Contact
                    						where AccountId = :acc.Id];
                    if(!lnom.isEmpty()) {
                    	String rmName = [Select Name From User Where Id = :uRM.Id].Name;
                        for(Contact c : lnom) {
                            c.OwnerId = uRM.Id;
                            c.Z_Titolare_Non_Attivo__c = rmName;
                        }
                        // Alzo la variabile che consente di modificare i Nominativi
                        VariabiliStatiche.runDisattivaCliente = true;
                        update lnom;
                        system.debug('ALB ACC Cambio Titolare in Disattivazione IN');

                        // Aggiorno l'oggetto Utente Portale se esiste in corrispondenza dei nominativi disattivati
                        List<Z_PortalUser__c> lpUser = [Select Id, Z_isEnabled__c, Z_Inattivo_x_decorrenza__c
                        								From Z_PortalUser__c
                        								Where Z_Contatto__c IN :lnom];
                        if(!lpUser.isEmpty()) {
                            for(Z_PortalUser__c lpu : lpUser) {
                                lpu.Z_isEnabled__c = false;
                                lpu.Z_Inattivo_x_decorrenza__c = true;
                            }
                            update lpUser;
                        }
                    }

                    // Aggiorno il Cliente
                    for(User u : lus) {
                        acc.OwnerId = uRM.Id;
                        acc.Z_Titolare_Non_Attivo__c = [Select Name
                        								From User
                        								Where Id = :uRM.Id].Name;
                    }

                } else {
                    acc.addError('DISATTIVAZIONE CLIENTE: errore in assegnazione alla Region di appartenenza.');
                    return;
                }
            } else {
                acc.addError('DISATTIVAZIONE CLIENTE: errore in assegnazione alla Region di appartenenza.');
                return;
            }
            // *** FINE ex Account_BU_Cambio_Titolare_in_disattivazione


            // Se un cliente è sede principale posso disattivarlo solo dopo aver verificato che non abbia sedi secondarie
            // ancora ATTIVE altrimenti devono essere disattivate prima quelle
            Integer pos = acc.Z_IDCliente__c.indexOf('-',0);
            String accPos = acc.Z_IDCliente__c.substring(0,pos+1)+'%';

            List<Account> accSecList = new List<Account>();
            if(acc.Z_Sede_Principale__c)
                accSecList = [Select Id, Name, Z_IDCliente__c
                              from Account
                              where Z_IDCliente__c like :accPos and
                              		Z_Sede_Principale__c = false and
                              		Z_Stato_Cliente__c = :Cost.cliAttivo];

            if(accSecList.isEmpty()) {

                //15/05/2012:ABorsani: controllo che i moduli intervento con stato differente da "Pre-fatturato"
                String modIntNonPreFatt;
                boolean isFirst = true;
                for(Z_Intervento__c modInt: [select id,Z_Num_Intervento_Man__c,Name
                                             from Z_Intervento__c
                                             where Z_Installatore__c = :acc.Id and
                                                   Z_Stato__c!= :Cost.ModInt_STAGE_PreFatturato])
                    if(!isFirst)
                        modIntNonPreFatt += ' - '+(modInt.Z_Num_Intervento_Man__c!=null? modInt.Z_Num_Intervento_Man__c : modInt.name);
                    else{
                        modIntNonPreFatt = (modInt.Z_Num_Intervento_Man__c!=null? modInt.Z_Num_Intervento_Man__c : modInt.name);
                        isFirst = false;
                    }

                if(modIntNonPreFatt!=null){

                    acc.addError('Impossibile disattivare il cliente a causa dei seguenti moduli intervento in stato differente da "'+
                                Cost.ModInt_STAGE_PreFatturato+'": '+modIntNonPreFatt);
                    return;
                } //if(modIntPreFatt!=null)

                // E' possibile disattivare solo clienti che non hanno Ticket APERTI
                // Modifica Bob 23/03/2011
                List<Case> caseList = [Select Id,CaseNumber
                                       from Case
                                       where AccountId = :acc.Id and
                                       		status != :Cost.Caso_Status_Chiuso ];
                if (caseList.IsEmpty() ) {

                    // E' possibile disattivare solo clienti che non sono presenti in opportunità aperte
                    // Roberto 15/04/2021
                    //List<Opportunity> opportunityList = [ Select AccountId, Id, Name, Codice_Opportunita__c, StageName
                    //                              from Opportunity
                    //                              where AccountId = :acc.Id and StageName != :Cost.STAGE_NAME_CHIUSA];
                    List<Opportunity> opportunityList = [ Select AccountId, Id, Name, Codice_Opportunita__c, StageName
                                                  from Opportunity
                                                  where AccountId = :acc.Id and  StageName NOT IN (:Cost.STAGE_NAME_CHIUSA, :Cost.STAGE_NAME_CHIUSA_PERSA,:Cost.STAGE_NAME_CHIUSA_TICKET,:Cost.STAGE_NAME_VINTA)];
                    if(opportunityList.isEmpty()){


                        // E' possibile disattivare solo clienti che non sono presenti in trattative aperte e che non siano Revocate o Annullate
                    // 06 Revocata, 04 Non Approvata, 07 Chiusa, 08 Annullata
                    List<Trattativa__c> trattList = [SELECT Id, Name, Descrizione__c, Cliente__c, GG_Punto_Vendita__c, Sede_Invio_MO_NC__c, Fase__c FROM Trattativa__c WHERE (Cliente__c = :acc.id OR GG_Punto_Vendita__c = :acc.id OR Sede_Invio_MO_NC__c= :acc.id ) AND
                    Fase__c != '06' AND Fase__c != '04' AND Fase__c != '07' AND Fase__c != '08' AND Trattativa_Chiusa__c= false ];

                    if(trattList.isEmpty()) {

                        // E' possibile disattivare solo clienti che non siano sedi di materiale omaggio per altri clienti
                        List<Account> accList = [Select Id, Name, Z_IDCliente__c
                        						from Account
                        						where Z_Sede_MO__c = :acc.Id];
                        if(accList.isEmpty()) {

                            // Riporto Titolare e Territorio nei campi visibili sul layout non attivo
                            acc.RecordTypeId = [Select Id
                            					from RecordType
                            					where Name = :Cost.AnagClienteNonAttivo limit 1 ].Id;

                            acc.Z_Titolare_Non_Attivo__c = [ Select Id, Name
                            								from User
                            								where Id = :acc.OwnerId limit 1 ].Name;
                            system.debug('H2O - Account OwnerId' + acc.OwnerId );
                            system.debug('H2O - Z_Titolare_Non_Attivo__c ' + acc.Z_Titolare_Non_Attivo__c );

                            List<UserTerritory2Association> utList = [Select Territory2Id
                            					from UserTerritory2Association
                            					where UserId = :acc.OwnerId
                            					limit 1 ];

                            if(!utList.isEmpty()){
                                system.debug('H2O - IdTerritorio ' + utList[0].Territory2Id );
                                acc.Z_Territori_Non_Attivo__c = [ Select Id, Name
                            									from Territory2
                            									where Id = :utList[0].Territory2Id limit 1 ].Name; 
                            }/*Migrazione Territory CHECK*/
                            system.debug('H2O - Z_Territori_Non_Attivo__c' + acc.id + 'PRIMA DELLA bicFuture.ContactUpdate');

                            // Disattivo anche i nominativi corrispondenti
                            /*system.debug('H2O - BU_Disattiva' + acc.id + 'PRIMA DELLA bicFuture.ContactUpdate');
                            bicFutureClass.ContactUpdate( acc.Id );
                            system.debug('H2O - BU_Disattiva - DOPO LA bicFuture.ContactUpdate');*/

                            List<Contact> lnom = [Select Id, RecordTypeId, Z_Stato_Nominativo__c, OwnerId
                            						from Contact
                            						where AccountId = :acc.Id];

                            String nomRecType = [Select Id
                            					from RecordType
                            					where Name = :Cost.anagNominativoNonAttivo
                            					limit 1].Id;
                            if(!lnom.isEmpty()){

                                for(Contact c : lnom) {
                                    c.RecordTypeId = nomRecType;
                                    c.Z_Stato_Nominativo__c = 'Non Attivo';
                                    system.debug('ALB - '+c.OwnerId);

                                    c.Z_Titolare_Non_Attivo__c = [Select Id, Name
                                    								from User
                                    								where Id = :c.OwnerId limit 1 ].Name;
                                }

                                VariabiliStatiche.runDisattivaCliente = true;
                                update lnom;
                                system.debug('ALB ACC Disattiva Cliente');
                            }
                        } else { // ACCOUNT
                            String accMO = 'clienti:';
                            for(Account a : accList)
                                accMO += ' '+a.Z_IDCliente__c+'('+a.Name+'); ';

                            acc.addError('Impossibile disattivare il cliente perché presente come Sede Invio MO nei seguenti '+accMO);
                            return;
                            }
                    } else { // Trattativa
                        String accTr = ': ';
                        for(Trattativa__c o :trattList)
                            accTr += ' '+o.Name+'('+o.Descrizione__c+'); ';

                        acc.addError('Impossibile disattivare il cliente perché esistono le seguenti trattative non chiuse in cui è coinvolto '+accTr);
                        return;
                        }
                    } else { // OPPORTUNITA
                        String accTr = ': ';
                        for(Opportunity o :opportunityList)
                            accTr += ' '+o.Name+'('+o.Codice_Opportunita__c+'); ';

                        acc.addError('Impossibile disattivare il cliente perché esistono le seguenti opportunità non chiuse in cui è coinvolto '+accTr);
                        return;
                    }
                 } else { // CASE
                    String accTr = ': ';
                    for(Case ca :caseList)
                        accTr += ' '+ca.Id +'('+ ca.CaseNumber+'); ';

                    acc.addError('Impossibile disattivare il cliente perché esistono ticket in stato diverso da CHIUSO e/o COMPLETO '+accTr);
                    return;
                }
            } else {
                acc.addError('Impossibile disattivare il cliente perché esistono sue sedi secondarie attive! Occorre disattivare prima quelle.');
                return;
            }

            // AFranzini - 14.06.2012: E' possibile disattivare un cliente solo se non è utilizzato in un progetto NON CHIUSO
            List<Z_Progetto__c> lPrg = [Select Z_Stato_dell_Opportunit__c, Z_Account__c, OwnerId, Name, Id, Z_ID_Opportunit__c
					                    From Z_Progetto__c
					                    Where Z_Stato_dell_Opportunit__c != :Cost.PROGETTO_STATO_CHIUSO
                                        and Z_Stato_dell_Opportunit__c != :Cost.PROGETTO_STATO_CHIUSURA_FORZATA
					                    and Z_Account__c = :acc.Id];
            if(!lPrg.isEmpty()) {
                String accPrg = ': ';
                for(Z_Progetto__c p :lPrg) {
                    accPrg += ' '+p.Z_ID_Opportunit__c+'('+p.Name+'); ';
                }
                acc.addError('Impossibile disattivare il cliente perché esistono i seguenti progetti non chiusi in cui è coinvolto '+accPrg);
                return;
            }

            // A.Franzini - 18.04.2014: non è possibile disattivare un cliente presente in un Impianto o in un Contratto ATTIVI
            // IMP - Installatore/Proprietario
            List<Asset> lImp = [Select Z_Cod_Impianto__c, Z_Cliente_Finale__c, Name, Id, AccountId, Status
			            		From Asset
			                    Where (AccountId = :acc.Id or Z_Cliente_Finale__c = :acc.Id) and
			                    		Status = '1'];
            if(!lImp.isEmpty()) {

                String accImp = ': ';
                for(Asset i :lImp) {
                    accImp += ' '+i.Name+'(Cod. '+i.Z_Cod_Impianto__c+'); ';
                }
                acc.addError('Impossibile disattivare il cliente perché esistono i seguenti impianti Attivi in cui è coinvolto '+accImp);
                return;
            }

            // IMP - Altro cliente coinvolto
            List<Z_Altri_Clienti_Coinvolti_Impianto__c> lAltroCliCoinv =
            				[Select Id, Name, Z_Impianto__r.Status, Z_Impianto__r.Name, Z_Impianto__r.Z_Cod_Impianto__c
                              From Z_Altri_Clienti_Coinvolti_Impianto__c
                              Where Z_Cliente__c = :acc.Id];
            if(!lAltroCliCoinv.isEmpty()) {
                String accImp2 = ': ';
                for(Z_Altri_Clienti_Coinvolti_Impianto__c cc :lAltroCliCoinv) {
                    if(cc.Z_Impianto__r.Status == '1') {
                        accImp2 += ' '+cc.Z_Impianto__r.Name+'(Cod. '+cc.Z_Impianto__r.Z_Cod_Impianto__c+'); ';
                    }
                }
                acc.addError('Impossibile disattivare il cliente perché esistono i seguenti impianti Attivi in cui è coinvolto '+accImp2);
                return;
            }

            // CONTR - Proprietario
            List<Contract> lContr = [Select Z_Codice_Contratto_Origine__c, Status, Name, Id, AccountId
            						From Contract
                      				Where AccountId = :acc.Id and Status = 'Attivato'];
            if(!lContr.isEmpty()) {
                String accContr = ': ';
                for(Contract c :lContr) {
                    accContr += ' '+c.Name+'; ';
                }
                acc.addError('Impossibile disattivare il cliente perché esistono i seguenti contratti Attivati in cui è coinvolto '+accContr);
                return;
            }

            // A.Franzini - 28.07.2014
            // ORDINE DI SERVIZIO - Richiedente o GG di Acquisto
            //05/03/2018:ABorsani: esclusione ordini di servizio chiusi o annullati
            //						CRM-968: Disattivazione Cliente - gestire gli ODS
            List<String> listStatusODS = new List<String>{Cost.ODS_CHIUSO, Cost.ODS_ANNULLATO};
            List<Z_OrdineServizio__c> lOds = [Select Id, Name, Z_Cliente__c, Z_GG_Acquisto__c
							            		From Z_OrdineServizio__c
							            		Where (Z_Cliente__c = :acc.Id or Z_GG_Acquisto__c= :acc.Id) and
							            				Stato__c NOT in :listStatusODS];
            if(!lOds.isEmpty()) {

                String accOds = ': ';
                for(Z_OrdineServizio__c ods :lOds){
                    accOds += ' '+ods.Name+'; ';
                }
                acc.addError('Impossibile disattivare il cliente perché esistono i seguenti Ordini di servizio in cui è coinvolto '+accOds);
                return;
            }

        } else

        // Solo gli amministratori possono RIATTIVARE un cliente perché solo a loro è aperto quel campo nel layout NON ATTIVO
        if (acc.Z_Stato_Cliente__c == Cost.cliAttivo && accOld.Z_Stato_Cliente__c == Cost.cliNonAttivo) {
            acc.RecordTypeId = [Select Id
            					from RecordType
            					where Name = :Cost.AnagClienteAttivo
            					limit 1].Id;

            // Riattivo i nominativi corrispondenti
            //List<Contact> lnom = [Select Id, RecordTypeId, Z_Stato_Nominativo__c from Contact where AccountId = :acc.Id];
            //String nomRecType = [ Select Id from RecordType where Name = :Cost.anagNominativoAttivo limit 1 ].Id;
            //for(Contact c : lnom) {
            //    c.RecordTypeId = nomRecType;
            //    c.Z_Stato_Nominativo__c = 'Attivo';
            //}
            //if(!lnom.isEmpty())
            //    update lnom;
        }
    }
}