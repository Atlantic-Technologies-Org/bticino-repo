/**
*   Author:         Federica Trapani
*   Creation Date:  22/11/2018
*   Description:    Trigger Handler for trigger Evento
*   Classe di Test: TEST_Evento
**/

public class EventoHandler {

    public void clienteNonAttivo(List<Event> listNew){
        Set<Id> setIdAccount = new Set<Id>();
        Map<Id, Account> mapAcc2Check = new Map<Id, Account>();

        for(Event myEv: listNew){
            if(String.isNotBlank(myEv.WhatId)){
                String s1 = String.valueof(myEv.WhatId);
                if(s1.startsWith('001')){setIdAccount.add(myEv.WhatId);}
            }
        }

        if(!setIdAccount.isEmpty()){
            mapAcc2Check = new Map<Id, Account>([SELECT Id, Z_Stato_Cliente__c FROM Account WHERE Id IN: setIdAccount]);
        }

        for(Event myEv: listNew){
            if(String.isNotBlank(myEv.WhatId)) {
                if(String.valueof(myEv.WhatId).startsWith('001')){
                    if(mapAcc2Check.get(myEv.WhatId).Z_Stato_Cliente__c != 'Attivo') {
                        myEv.addError(Label.EventiAccountNonAttivi);
                    }
                }
            }
        }
    }

    public void updateIndirizzo(List<Event> triggerNew, Boolean isNew){ //trigger beforeInsert, popolo i campi indirizzo di Event prendendoli dai rispettivi campi popolati sul WhatId legato
        if(triggerNew.size()>0){
            Map<String,String> whatTypeId = new Map<String,String>();
            whatTypeId.put('001','Account');
            whatTypeId.put('a1E','Lavoro');
            whatTypeId.put('006','Opty');
            Set<Id> setParentId = new Set<Id>();
            for(Event evento:triggerNew){
                //20190207 ftrapani. Popolo il subject come l'EvtType solo se il whatId è vuoto
                if(string.IsBlank(evento.Subject) && evento.WhatId == null){
                    evento.Subject = evento.Z_EvtType__c;
                }

                if(evento.WhatId != null){
                    setParentId.add(evento.WhatId);
                }
            }

            system.debug('setParentId ' + setParentId);
            if(setParentId.size()>0){
                List<Account> accountList      = [SELECT Name, BillingLatitude, BillingLongitude, BillingPostalCode, BillingStreet, BillingState, BillingCity, BillingCountry FROM Account WHERE Id in :setParentId];
                Map<Id,Account> accountMap = new Map<Id,Account>();
                if(accountList.size()>0){
                    for(Account acc : accountList){
                        accountMap.put(acc.Id,acc);
                    }
                }

                List<Z_Progetto__c> lavoriList = [SELECT Name, Z_Latitudine__c, Z_Longitudine__c, Z_CAP__c, Z_Indirizzo__c, Z_Provincia__c, Z_citta__c, Z_Nazione__c FROM Z_Progetto__c WHERE Id in :setParentId];
                Map<Id,Z_Progetto__c> lavoriMap = new Map<Id,Z_Progetto__c>();
                if(lavoriList.size()>0){
                    for(Z_Progetto__c lav : lavoriList){
                        lavoriMap.put(lav.Id,lav);
                    }
                }


                List<Opportunity> optyList     = [SELECT Name, Z_Latitudine__c, Z_Longitudine__c, Cantiere_CAP__c, Cantiere_via__c, Cantiere_provincia__c, Cantiere_citta__c, Cantiere_Nazione__c FROM Opportunity WHERE Id in :setParentId];
                Map<Id,Opportunity> optyMap = new Map<Id,Opportunity>();
                if(optyList.size()>0){
                    for(Opportunity opp : optyList){
                        optyMap.put(opp.Id,opp);
                    }
                }

                for(Event evento:triggerNew){
                  if(evento.Z_EvtType__c == Cost.EVENT_VISITA || evento.Z_EvtType__c == Cost.EVENT_ATTIVITA) {
                      if(evento.WhatId!=null){
                          Decimal lat;
                          Decimal lon;
                          String cap;
                          String via;
                          String prov;
                          String loc;
                          String naz;

                          String whatType = whatTypeId.get((String.valueOf(evento.WhatId)).substring(0,3));
                          if(whatType=='Account' && accountList.size()>0){
                              Account accountToProcess = accountMap.get(evento.WhatId);
                              lat  = accountToProcess.BillingLatitude;
                              lon  = accountToProcess.BillingLongitude;
                              cap  = accountToProcess.BillingPostalCode;
                              via  = accountToProcess.BillingStreet;
                              prov = accountToProcess.BillingState;
                              loc  = accountToProcess.BillingCity;
                              naz  = accountToProcess.BillingCountry;
                          } else if(whatType=='Lavoro' && lavoriList.size()>0){
                              Z_Progetto__c lavoroToProcess = lavoriMap.get(evento.WhatId);
                              lat  = lavoroToProcess.Z_Latitudine__c;
                              lon  = lavoroToProcess.Z_Longitudine__c;
                              cap  = lavoroToProcess.Z_CAP__c;
                              via  = lavoroToProcess.Z_Indirizzo__c;
                              prov = lavoroToProcess.Z_Provincia__c;
                              loc  = lavoroToProcess.Z_citta__c;
                              naz  = lavoroToProcess.Z_Nazione__c;
                          } else if(whatType=='Opty' && optyList.size()>0){
                              Opportunity optyToProcess = optyMap.get(evento.WhatId);
                              lat  = optyToProcess.Z_Latitudine__c;
                              lon  = optyToProcess.Z_Longitudine__c;
                              cap  = optyToProcess.Cantiere_CAP__c;
                              via  = optyToProcess.Cantiere_via__c;
                              prov = optyToProcess.Cantiere_provincia__c;
                              loc  = optyToProcess.Cantiere_citta__c;
                              naz  = optyToProcess.Cantiere_Nazione__c;
                          }

                          Boolean noOneField = false;
                          Boolean atLeast1isDifferent = false;
                          if(
                              String.isBlank(evento.Z_CAP__c) &&
                              String.isBlank(evento.Z_Via__c) &&
                              String.isBlank(evento.Z_Localit__c) &&
                              String.isBlank(evento.Z_nazione__c) &&
                              String.isBlank(evento.Z_CliProvincia__c)
                              ){
                                noOneField = true;
                          } else {
                              if(
                                  evento.Z_CAP__c!=cap ||
                                  evento.Z_Via__c!= via ||
                                  evento.Z_Localit__c!= loc ||
                                  evento.Z_nazione__c!= naz ||
                                  evento.Z_CliProvincia__c!= prov
                              ){
                                  atLeast1isDifferent = true;
                                  evento.Z_Latitudine__c = '';
                                  evento.Z_Longitudine__c = '';
                              } else {
                                  evento.Z_Latitudine__c = String.valueOf(lat);
                                  evento.Z_Longitudine__c = String.valueOf(lon);
                              }
                          }

                          evento.Z_Latitudine__c   = noOneField && !atLeast1isDifferent?String.valueOf(lat):evento.Z_Latitudine__c;
                          evento.Z_Longitudine__c  = noOneField && !atLeast1isDifferent?String.valueOf(lon):evento.Z_Longitudine__c;
                          evento.Z_CAP__c          = noOneField?cap:evento.Z_CAP__c;
                          evento.Z_Via__c          = noOneField?via:evento.Z_Via__c;
                          evento.Z_Localit__c      = noOneField?loc:evento.Z_Localit__c;
                          evento.Z_nazione__c      = noOneField?naz:evento.Z_nazione__c;
                          evento.Z_CliProvincia__c = noOneField?prov:evento.Z_CliProvincia__c;
                      }

                        // Roberto 23/11/2018 - BIC-Switch 125
                        //20190207 ftrapani : popolo il subject per i restanti eventi che hanno il what id popolato
                        system.debug('evento.Subject ' + evento.Subject);
                        if(evento.WhatId!=null) {
                            String subject  = '';
                            String whatType = whatTypeId.get((String.valueOf(evento.WhatId)).substring(0,3));
                            if(whatType=='Account' && accountList.size()>0){
                                Account accountToProcess = accountMap.get(evento.WhatId);
                                subject = accountToProcess.Name;
                            } else if(whatType=='Lavoro' && lavoriList.size()>0){
                                Z_Progetto__c lavoroToProcess = lavoriMap.get(evento.WhatId);
                                subject = lavoroToProcess.Name;
                            } else if(whatType=='Opty' && optyList.size()>0){
                                Opportunity optyToProcess = optyMap.get(evento.WhatId);
                                subject = optyToProcess.Name;
                            }
                            //20190207 ftrapani : se il "related to" fa riferimento a Account/Lavoro/Opty concateno type al related, altrimenti ribalto solo il tipo di evento
                            if(String.isBlank(evento.Subject)){
                                if(String.isNotBlank(subject)){
                                    evento.Subject = evento.Z_EvtType__c + ' - ' + subject;
                                }else {
                                    evento.Subject = evento.Z_EvtType__c;
                                }
                            } else {
                                if(String.isNotBlank(subject) && isNew){
                                    String subjectNoSpace = evento.Subject.replace(' ','');
                                    if(subjectNoSpace!=evento.Z_EvtType__c+''+subject){
                                        evento.Subject = evento.Z_EvtType__c + ' - ' + subject;
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}