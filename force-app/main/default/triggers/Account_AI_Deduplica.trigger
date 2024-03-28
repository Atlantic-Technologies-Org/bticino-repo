/*
    Test classes: Test_WFCA, Test_WFCAFG, Test_Account, Test_WebServices_New
*/
trigger Account_AI_Deduplica on Account (after insert) {
    
    String debugPrefix = '### Trigger Account_AI_Deduplica ';
    
    //05/02/2016:ABorsaniaggiunto isBypassTrigger
    if (!WFCAFGUtilities.stop && (!TriggerUtilities.isDisableForUser() || TriggerUtilities.isBypassTrigger)){
        
        Account lockedAcc = Trigger.new[0];
        Account acc = lockedAcc.clone(true);
        Account oldAcc = acc;// necessario per far funzionare willBeDuplicate

        String roleName ='';
        // 11/06/18: EScudo, aggiunto per nuovo campo area su utente
        String userArea = '';

        // Normalizzazione
        acc.Z_Name_Norm__c = Normalization.BasicNormalize(acc.Name);
        acc.Z_BillingStreet_Norm__c = Normalization.NormalizeAddress(acc.BillingStreet);
        acc.Z_BillingCity_Norm__c = Normalization.BasicNormalize(acc.BillingCity);
        acc.Z_Phone_Norm__c = Normalization.BasicNormalize(acc.Phone);

        // In caso di inserimento da conversione Lead-Account, il tipo di record scelto è il primo in ...
        // ordine di ID Salesforce presente nella tabella ApexTrigger. Perciò in questo caso va impostato esplicitamente
        if (acc.Z_Da_Prospect__c){acc.RecordTypeId = Cost.RECORD_TYPE_CAB;}


        // Controllo di deduplica
        // Si usa lockedAcc perché potrebbero esserci degli errori da visualizzare

        //31/10/2013:ABorsani: aggiunta variabile stopAccountDuplicateCheck per bloccare
        //                     il trigger quando sono creati i clienti da portale IAM
        //20/11/2013 BUGFIX  su VariabiliStatiche.stopAccountDuplicateCheck
        //if (VariabiliStatiche.stopAccountDuplicateCheck) return;
        if (VariabiliStatiche.stopAccountDuplicateCheck || !AccountUtilities.willBeDuplicate(lockedAcc,oldAcc,true,Cost.duplThreshold))
        {
            // Controllo che Z_Sede_Principale__c e Z_Riferimento_Codifica__c siano valorizzati alternativamente
            Boolean token = true;

            if (acc.Z_Sede_Principale__c && acc.Z_Riferimento_Codifica__c != null){token = false;lockedAcc.addError('Se si vuole inserire una sede principale il campo Riferimento Codifica non deve essere valorizzato');}
            if (!acc.Z_Sede_Principale__c && acc.Z_Riferimento_Codifica__c == null){token = false;lockedAcc.addError('Se si vuole inserire una sede secondaria il campo Riferimento Codifica è obbligatorio');}

            system.debug(debugPrefix+'VariabiliStatiche.selMacroCatAcc '+VariabiliStatiche.selMacroCatAcc);
            if (token)
            {
                Account tmpAcc = lockedAcc.clone(true);

                if (acc.Z_Sede_Principale__c)
                {
                    // Codice Cliente e Numero Sedi
                    // Codice cliente e codice servizi sono già valorizzati se il cliente era un prospect
                    //20/02/2014:ABorsani: aggiunta condizione (acc.Z_Da_Prospect__c && acc.Z_Codice_Servizi__c==null) per conversione lead
                    if (!acc.Z_Da_Prospect__c || (acc.Z_Da_Prospect__c && acc.Z_Codice_Servizi__c==null))
                    {
                        // Codice Cliente
                        acc.Z_IDCliente__c = CodificaCliente.getCodiceCliente() + '-001';

                        //Codice Servizi
                        //03/11/2011:ABorsani: il codice servizi viene determinato dopo la verifica
                        //                     sulla region
                        //acc.Z_Codice_Servizi__c = CodiceServizi.getCodiceServizi();
                    }
                }
                else
                {
                    // Codice Sede - non creo sedi secondarie da prospect
                    acc.Z_IDCliente__c = CodificaCliente.getCodiceSede(acc.Z_Riferimento_Codifica__c);acc.Z_Numero_Sedi__c = 0;

                    //Codice Servizi
                    //03/11/2011:ABorsani: il codice servizi viene determinato dopo la verifica
                    //                     sulla region
                    //acc.Z_Codice_Servizi__c = CodiceServizi.getCodiceServizi();
                }

                //acc.Z_Codice_Servizi__c = tmpAcc.Z_Codice_Servizi__c;

                // 08.10.2010: Alberto - commentato per nuovo inserimento Clienti
                // Valorizzazione neutra dell'elenco correlato Marchi
                //if (!acc.Z_Da_Prospect__c)
                //{
                //    Z_Marchio_Account__c ma = new Z_Marchio_Account__c();
                //
                //    ma.Z_Id_Account__c = acc.Id;
                //    ma.Z_Marchio__c = Cost.MARCHIO_BT;
                //    ma.Z_Categoria__c = '000 - NESSUNA CATEGORIA';
                //    ma.Z_Macrocategoria__c = Cost.CATANDMACROCAT.get(ma.Z_Categoria__c);
                //    //ma.Z_Macrocategoria__c = [select Z_Valore__c from Z_Liste_Valori__c where Name = 'CATEGORIA - MACROCATEGORIA' AND Z_Codice__c = :ma.Z_Categoria__c].Z_Valore__c;
                //    ma.Z_Codice_Importanza__c = 'E';
                //
                //    insert ma;
                //}

                ////27/07/2011:ABorsani: imposto la macrocategoria su CAT per i clienti creati da portale
                //if((VariabiliStatiche.runClienteWizard && VariabiliStatiche.isCatUser))
                //  acc.Z_Macrocategoria__c = Cost.MACROCAT_CAT;

                // Annullamento Z_Riferimento_Codifica__c
                acc.Z_Riferimento_Codifica__c = null;

                // Region
                system.debug(debugPrefix+'acc '+acc);
                acc = AccountUtilities.setRegion(acc);
                system.debug(debugPrefix+'region: ' + acc.Z_Region__c);

                // Eseguo un ulteriore controllo sul fatto che la region debba corrispondere al ruolo ...
                // ... nel caso in cui quest'ultimo sia specifico per una certa region
                //16/12/2013:ABorsani: la query seguente genera eccezione se l'autore dell'azione sia l'utente del portale,
                //                      in quanto questi NON possiede alcun ruolo
                //roleName = [select Name from UserRole where Id = :UserInfo.getUserRoleId()].Name;
                roleName = AccountUtilities.getUserRoleName();
                userArea = AccountUtilities.getUserArea();

                system.debug(debugPrefix+'ruolo: ' + roleName);

                // Gli utenti il cui ruolo contiene -RXX (agenti, segretarie, coordinatori, FTC) devono creare clienti ...
                // ... solo nella region d'appartenenza (XX)
                // Gli utenti il cui ruolo contiene DIY devono creare clienti solo nelle region DIY

                //20/07/2011:ABorsani: verifico i valori dell'area di competenza
                if(!VariabiliStatiche.isCatUser && acc.Z_Canale_territori__c == Cost.CANALE_TERRITORI_STC_CAT){lockedAcc.addError('Non è possibile selezionare l\'area di competenza ['+Cost.CANALE_TERRITORI_STC_CAT+']');}
                    
                else
                    if(VariabiliStatiche.isCatUser && acc.Z_Canale_territori__c != Cost.CANALE_TERRITORI_STC_CAT){lockedAcc.addError('E\' possibile selezionare SOLO l\'area di competenza ['+Cost.CANALE_TERRITORI_STC_CAT+']');}
                            
                        else
                        {
                            // Se il cliente inserito da un utente STC viene forzato come titolare l'RM
                            // Codice valido solo in inserimento
                            //18/07/2011:ABorsani: aggiunta condizione sull'utente
                            //16/12/2013:ABorsani: gestitone titolare RM da portale web
                            //07/02/2013:RTocchella: inserito ruolo MSE
                            //MMARINELLI BICSWT-1446 CREAZIONE CLIENTE Aggiunta condizione per ruoli FTC

                            //EC;CFI;GD;IT;
///QUI
                            riassegnazioneAccountFTC2RVM__c mc = riassegnazioneAccountFTC2RVM__c.getInstance();
                            List<String> listMacroCat1 = new List<String>();
                            if(String.isNotBlank(mc.accountMacroCat__c)){listMacroCat1 = mc.accountMacroCat__c.split(';');}
                            Set<String> setMacroCat1 = new Set<String>();
                            for(String my : listMacroCat1){setMacroCat1.add(my);}

                            List<String> listMacroCat2 = new List<String>();
                            if(String.isNotBlank(mc.AccountMacroCat2__c)){listMacroCat2 = mc.AccountMacroCat2__c.split(';');}
                            Set<String> setMacroCat2 = new Set<String>();
                            for(String my : listMacroCat2){setMacroCat2.add(my);}

                            List<String> listMacroCat3 = new List<String>();
                            if(String.isNotBlank(mc.AccountMacroCatCreator__c)){listMacroCat3 = mc.AccountMacroCatCreator__c.split(';');}
                            Set<String> setMacroCat3 = new Set<String>();
                            for(String my : listMacroCat3){setMacroCat3.add(my);}

                            List<String> listMacroCat4 = new List<String>();
                            if(String.isNotBlank(mc.AccountMacroCatArea__c)){listMacroCat4 = mc.AccountMacroCatArea__c.split(';');}
                            Set<String> setMacroCat4 = new Set<String>();
                            for(String my : listMacroCat4){setMacroCat4.add(my);}
                            
                            String userInd = mc.UserInd__c;
                            List<User> listUserQuery = new List<User>();
                            if(setMacroCat1.contains(acc.Z_MacroCat__c)){
                                listUserQuery = [SELECT     Id
                                                    FROM    User
                                                    WHERE   Username IN : mc.Users__c.split(';')];
                                
                                //23/01/2024:ABorsani:replaced for BICSWT-1446 CREAZIONE CLIENTE
                                //acc.ownerid = listUserQuery[0].Id;
                                AccountUtilities.initAccOwner(acc, listUserQuery);
                                //
								
                                if ( acc.Z_Canale_Territori__c == cost.CANALE_TERRITORI_STC && !roleName.startsWith(cost.RUOLO_STC)){lockedAcc.Z_Canale_Territori__c.addError('Non è possibile impostare l\'area di competenza STC - Call Center');}
                                if ( acc.Z_Canale_Territori__c != cost.CANALE_TERRITORI_STC && roleName.startsWith(cost.RUOLO_STC)){acc.Z_Canale_Territori__c = Cost.CANALE_TERRITORI_STC;}
                            }
                            else if(setMacroCat2.contains(acc.Z_MacroCat__c)){
                                listUserQuery = [SELECT Id
                                                    FROM User
                                                    WHERE Username IN : mc.User2__c.split(';')];
                                
                                //23/01/2024:ABorsani:replaced for BICSWT-1446 CREAZIONE CLIENTE
                                //acc.ownerid = listUserQuery[0].Id;
                                AccountUtilities.initAccOwner(acc, listUserQuery);
                                //
                                
                                if (acc.Z_Canale_Territori__c == cost.CANALE_TERRITORI_STC && !roleName.startsWith(cost.RUOLO_STC)) {lockedAcc.Z_Canale_Territori__c.addError('Non è possibile impostare l\'area di competenza STC - Call Center');}
                                if (acc.Z_Canale_Territori__c != cost.CANALE_TERRITORI_STC && roleName.startsWith(cost.RUOLO_STC)) {acc.Z_Canale_Territori__c = Cost.CANALE_TERRITORI_STC;}
                            }
                            else if(setMacroCat3.contains(acc.Z_MacroCat__c)){
                                if (acc.Z_Canale_Territori__c == cost.CANALE_TERRITORI_STC && !roleName.startsWith(cost.RUOLO_STC)) {lockedAcc.Z_Canale_Territori__c.addError('Non è possibile impostare l\'area di competenza STC - Call Center');}
                                if (acc.Z_Canale_Territori__c != cost.CANALE_TERRITORI_STC && roleName.startsWith(cost.RUOLO_STC)) {acc.Z_Canale_Territori__c = Cost.CANALE_TERRITORI_STC;}
                            }
                            else if(setMacroCat4.contains(acc.Z_MacroCat__c)){
                                
                                if (acc.Z_Region__c != Cost.FOREIGN_STARTS_WITH) {

                                    if(roleName.contains(Cost.RUOLO_DIY)){
                                        
                                        listUserQuery = [SELECT Id
                                                        FROM    User
                                                        WHERE   Username IN : mc.UserInd__c.split(';')];
                                        
                                        //23/01/2024:ABorsani:replaced for BICSWT-1446 CREAZIONE CLIENTE
                                        //acc.ownerid = listUserQuery[0].Id;
                                        AccountUtilities.initAccOwner(acc, listUserQuery);
                                        //
                                        
                                    }else if(!roleName.contains(Cost.RUOLO_DIY)){
                                        
                                        User rmUser = AccountUtilities.getRMAttivo(acc.Z_MacroArea__c);
                                        
                                        //23/01/2024:ABorsani:replaced for BICSWT-1446 CREAZIONE CLIENTE
                                        //acc.ownerId = rmUser.Id;
                                        if(rmUser.Id!=null){
                                            listUserQuery.add(rmUser);
                                        }
                                        AccountUtilities.initAccOwner(acc, listUserQuery);
                                        //
                                    }

                                }
                                if (acc.Z_Canale_Territori__c == cost.CANALE_TERRITORI_STC && !roleName.startsWith(cost.RUOLO_STC)) {lockedAcc.Z_Canale_Territori__c.addError('Non è possibile impostare l\'area di competenza STC - Call Center');}
                                if (acc.Z_Canale_Territori__c != cost.CANALE_TERRITORI_STC && roleName.startsWith(cost.RUOLO_STC)) {acc.Z_Canale_Territori__c = Cost.CANALE_TERRITORI_STC;}
                            }
                            
/*
                            if(setMacroCat1.contains(acc.Z_MacroCat__c)){
                                System.debug('###MIRKO::I IF');
                                List<String> WHERECOND = mc.Users__c.split(';');
                                User IT, NoIT;
                                for(User us: [SELECT Id, Division FROM	User WHERE	Username IN :WHERECOND]){
                                    if(us.Division=='IT'){IT = us;}else{NOIT = us;}
                                }
                                if (acc.Z_MacroCat__c == 'IT') {
                                    if(IT!=null) {
                                        acc.ownerid = IT.id;
                                    }//Monteduro
                        }
                                else {
                                    if(noIT!=null) {
                                        acc.ownerid = NoIT.id;
                                    }//Marelli Federico
                                }

                            }
                            else if(setMacroCat2.contains(acc.Z_MacroCat__c)) {
                                System.debug('###MIRKO::II IF');
                                //RIMANE OWNER CHI CREA

                            }
                            else {
                                System.debug('###MIRKO::III IF');
                                if (acc.Z_Region__c != Cost.FOREIGN_STARTS_WITH) {
                                    System.debug('###MIRKO::III IF RMV');
                                    User rmUser = AccountUtilities.getRMAttivo(acc.Z_MacroArea__c); acc.ownerId = rmUser.Id;
                                }
                                if (acc.Z_Canale_Territori__c == cost.CANALE_TERRITORI_STC && !roleName.startsWith(cost.RUOLO_STC)) {
                                    System.debug('###MIRKO::III IF BLOCCO');
                                    lockedAcc.Z_Canale_Territori__c.addError('Non è possibile impostare l\'area di competenza STC - Call Center');
                                }
                                if (acc.Z_Canale_Territori__c != cost.CANALE_TERRITORI_STC && roleName.startsWith(cost.RUOLO_STC)) {
                                    System.debug('###MIRKO::III IF SERENO');
                                    acc.Z_Canale_Territori__c = Cost.CANALE_TERRITORI_STC;
                                }
                            }
*/

                            System.debug(debugPrefix+'::III acc.OwnerId::'+acc.OwnerId);
                            //16/12/2013:ABorsani: aggiunto parametro roleName
                            if (AccountUtilities.isRegionOK(acc.Z_MacroArea__c, userArea)){
                                WFCAFGUtilities.stop = true;

                                update acc;

                                //04/11/2011:ABorsani:calcolo codice servizi in base alla  macrocategoria
                                if(VariabiliStatiche.selMacroCatAcc!=null){
                                    if(VariabiliStatiche.selMacroCatAcc.startsWith(Cost.MACROCAT_CAT) || VariabiliStatiche.selMacroCatAcc.startsWith(Cost.MACROCAT_AGE)){CodiceServizi.setCodServToAccount(acc, true);} else{CodiceServizi.setCodServToAccount(acc, false);}
                                }
                                else
                                    //20/02/2014:ABorsani: aggiunta condizione (acc.Z_Da_Prospect__c && acc.Z_Codice_Servizi__c==null) per conversione lead
                                    if (!acc.Z_Da_Prospect__c || (acc.Z_Da_Prospect__c && acc.Z_Codice_Servizi__c==null)) {
                                        CodiceServizi.setCodServToAccount(acc, false);
                                    }

                                // AFranzini - 04.05.2011:
                                // Ricalcolo il numero delle sedi Attive per la nuova sede aggiunta e per le altre già esistenti di quel cliente.
                                // Nel caso di inserimento di un nuovo cliente non serve chiamare questo metodo perché quel nuovo cliente è sede principale
                                // e non ha sedi secondarie, pertanto il numero di sue sedi attive è per forza uguale a 1
                                if(!acc.Z_Sede_Principale__c){CalcolaNumeroSedi.getNumeroSedi(acc); }

                                system.debug(debugPrefix+'calcNSedi da Deduplica');
                            }
                            else {
                                lockedAcc.addError('Si sta inserendo un un cliente finendo al di fuori della propria region. Controllare indirizzo e area di competenza.');
                            }
                        }
            } //if (token)
        } //if (!AccountUtilities.willBeDuplicate(lockedAcc,oldAcc,true,Cost.duplThreshold))
    } //if (!WFCAFGUtilities.stop && !TriggerUtilities.isDisableForUser() )
}