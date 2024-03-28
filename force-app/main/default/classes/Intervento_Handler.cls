/**
*   Autore:             Andrea Borsani
*   Data creazione:     23/09/2011
*   Modifica:           -
*   Descrizione:        contiene i metodi invocati dai bottoni che operano con i moduli intervento
**/
global class Intervento_Handler 
{
    webservice static String createModulo(Id evtId)
    {
        Savepoint sp = Database.setSavepoint();
        
        try
        {
            //03/04/2012:ABorsani: aggiunto campi Z_TicketId__c e Z_OggTicket__c, Z_NumTicket__c
            Event evt= [select  Z_Ticket__r.Account.Z_Macrocat__c,          //30/05/2016 - Rotatori - CRM-305
                                Z_Ticket__r.Z_Utente_Finale_RagSoc__c,      //30/05/2016 - Rotatori - CRM-305
                                Z_Ticket__r.Z_Utente_Finale_Indirizzo__c,   //30/05/2016 - Rotatori - CRM-305
                                Z_Ticket__r.Z_Utente_Finale_Localita__c,    //30/05/2016 - Rotatori - CRM-305
                                Z_Ticket__r.Z_Utente_Finale_Cap__c,         //30/05/2016 - Rotatori - CRM-305
                                Z_Ticket__r.Z_Utente_Finale_Provincia__c,   //30/05/2016 - Rotatori - CRM-305
                                Z_Ticket__r.Z_Utente_Finale_Telefono__c,    //30/05/2016 - Rotatori - CRM-305
                                Z_Ticket__r.Z_Utente_Finale_Email__c,id,    //30/05/2016 - Rotatori - CRM-305
                                Z_Ticket__r.Z_Esigenza_Cliente__c,          //30/05/2016 - Rotatori - CRM-305
                                Z_Ticket__r.CreatedDate,                    //30/05/2016 - Rotatori - CRM-305
                                Z_Ticket__r.Z_Caso_Soluzione__c,            //20/06/2016 - Rotatori - CRM-305 - il campo Soluzione del ticket non è riportato, andrebbe fatto portandolo nello stesso campo Note dove è riportata l'esigenza cliente
                                Z_Ticket__r.AccountId,
                                Z_Ticket__r.CaseNumber,
                                Z_Tipo_Intervento__c, 
                                WhatId, 
                                What.Type,
                                Z_Localit__c,
                                //Z_Telefono__c,
                                Z_Intervento_garanzia__c,
                                Z_EvtType__c,
                                ActivityDate,
                                Z_Ticket__r.Account.Name, 
                                Subject, 
                                Z_ImpiantoID__c, 
                                Z_OrdineServizioID__c, 
                                //Z_Numero_Ordine_di_Servizio__c,
                                AccountId,
                                OwnerId,
                                Z_InterventoCreato__c
                        from Event where id= :evtid for update];
            
            if(evt.WhatId!=null && evt.What.Type=='Z_Intervento__c')
            {
                    return 'Risulta già associato un modulo intervento';
            }
            else
            {
                //24/10/2011:Aborsani: rimossa condizione in quanto non più necessaria
                //evt.Z_Intervento_garanzia__c==Cost.IntervInGaranzia &&
                if(evt.Z_EvtType__c == Cost.evtIntervTec || evt.Z_EvtType__c == Cost.evtMessaInServiz)
                {
                        if(evt.Z_Tipo_Intervento__c==null) return 'Specificare un valore su "'+ Event.Z_Tipo_Intervento__c.getDescribe().getLabel() +'"';
                    
                        //Creazione modulo intervento
                        Z_Intervento__c modInt = new Z_Intervento__c();
                        //Recupero il tipo di record tramite l'etichetta
                        List<RecordType> listRT = [select id from RecordType where name= :(evt.Z_Tipo_Intervento__c+' (Draft)')
                                                    and SobjectType='Z_Intervento__c'];
                        
                        String objType;
                
                        if(!listRt.isEmpty())
                        {
                            if(evt.Z_Ticket__c != null)
                            {
                                if(evt.Z_Ticket__r.Account.Z_Macrocat__c != 'CFI')
                                {
                                    if(evt.Z_Ticket__r.Z_Utente_Finale_RagSoc__c != null)       modInt.Z_CliCognome__c      =   evt.Z_Ticket__r.Z_Utente_Finale_RagSoc__c;
                                    if(evt.Z_Ticket__r.Z_Utente_Finale_Indirizzo__c != null)    modInt.Z_CliStreet__c       =   evt.Z_Ticket__r.Z_Utente_Finale_Indirizzo__c;
                                    if(evt.Z_Ticket__r.Z_Utente_Finale_Localita__c != null)     modInt.Z_CliLocalita__c     =   evt.Z_Ticket__r.Z_Utente_Finale_Localita__c;
                                    if(evt.Z_Ticket__r.Z_Utente_Finale_Cap__c != null)          modInt.Z_CliCAP__c          =   evt.Z_Ticket__r.Z_Utente_Finale_Cap__c;
                                    if(evt.Z_Ticket__r.Z_Utente_Finale_Provincia__c != null)    modInt.Z_CliProvincia__c    =   evt.Z_Ticket__r.Z_Utente_Finale_Provincia__c;
                                    if(evt.Z_Ticket__r.Z_Utente_Finale_Telefono__c != null)     modInt.Z_CliTelefono__c     =   evt.Z_Ticket__r.Z_Utente_Finale_Telefono__c;
                                    if(evt.Z_Ticket__r.Z_Utente_Finale_Email__c != null)        modInt.Z_CliEmail__c        =   evt.Z_Ticket__r.Z_Utente_Finale_Email__c;
                                    //if(evt.ActivityDate != null)                              modInt.Z_DataIntervento__c  =   evt.ActivityDate;
                                    if(evt.Z_Ticket__r.Account != null)                         modInt.Z_Installatore__c    =   evt.Z_Ticket__r.AccountId;
                                    
                                }
                                else
                                {   
                                    modInt.Z_ClienteFinale__c   =   evt.Z_Ticket__r.AccountId;
                                    modInt.Z_CliCognome__c      =   null;
                                    modInt.Z_Installatore__c    =   null;
                                    modInt.Z_CliStreet__c       =   null;
                                    modInt.Z_CliLocalita__c     =   null; 
                                    modInt.Z_CliCAP__c          =   null;
                                    modInt.Z_CliProvincia__c    =   null;
                                    modInt.Z_CliTelefono__c     =   null;
                                    modInt.Z_CliEmail__c        =   null;
                                }
                                
                                modInt.Z_EsigenzaCliente__c     =   'Esigenza cliente: '+evt.Z_Ticket__r.Z_Esigenza_Cliente__c +' - Note: '+ evt.Z_Ticket__r.Z_Caso_Soluzione__c;
                                modInt.Z_Ticket__c              =   evt.Z_Ticket__c;
                                modInt.Z_DataRichiesta__c       =   date.newinstance(evt.Z_Ticket__r.CreatedDate.year(), evt.Z_Ticket__r.CreatedDate.month(), evt.Z_Ticket__r.CreatedDate.day()); 
                                modInt.OwnerId                  =   evt.OwnerId;
                                
                                //Rotatori - 29/06/2016 - Recupero il tipo di Oggetto a cui si riferisce l'id
                                //se verifico che non è un Utente ma è un Calendario, restituisco un errore parlante.
                                objType = evt.OwnerId.getSobjectType().getDescribe().getName(); //Se è "Calendar" errore per assegnazione errata
                                
                                modInt.Z_Num_Intervento_Man__c  =   evt.Z_Ticket__r.CaseNumber;
                                
                                if(evt.Z_Ticket__r.Account!=null)
                                evt.Subject = evt.Z_EvtType__c +' - '+ evt.Z_Ticket__r.Account.Name;
                            }
                            
                            if(evt.Z_Intervento_garanzia__c!=null)
                                modInt.Z_Garanzia__c = (evt.Z_Intervento_garanzia__c==Cost.IntervInGaranzia ? Cost.ModInt_InGaranzia:
                                                                                                            Cost.ModInt_NonGaranzia);
                            
                            modInt.Z_Tipo_Intervento__c = evt.Z_Tipo_Intervento__c;
                            
                        //06.06.2014 - A.Franzini: Inserisco l'ID dell'Ordine di Servizio e dell'Impianto
                            if(evt.Z_OrdineServizioID__c != null) 
                                modInt.Z_OrdineServizioID__c = evt.Z_OrdineServizioID__c;
                            
                            if(evt.Z_ImpiantoID__c != null) 
                                modInt.Z_ImpiantoID__c = evt.Z_ImpiantoID__c;
                            
                            modInt.recordTypeId = listRT[0].Id;
                            System.debug('***modInt: '+modInt);
                            try
                            {
                                insert modInt; 
                            }
                            catch(DMLException e)
                            {
                                if(objType == 'Calendar')
                                    return 'Necessario assegnare appuntamento ad un tecnico';
                                else
                                    return 'Errore: '+e;
                            }

                            evt.WhatId = modInt.Id;
                            evt.Z_InterventoCreato__c = true;
                            
                            //31/10/2011:ABorsani: imposto il flag affinchè l'oggetto mantenga il nome del CAT
                            VariabiliStatiche.runCreateModulo = true;
                            update evt;
                            VariabiliStatiche.runCreateModulo = false;
                            
                            return null;                            
                            
                            //24/05/2016 - Rotatori - CRM-305
                            /*if(evt.Z_EvtType__c == Cost.evtIntervTec){  
                                if(evt.Z_OggTicket__c!=Cost.tktOgg_SupportoApp) //24/05/2016 - Rotatori - CRM-305 - Tolta condizione: evt.Z_TicketId__c==null || 
                                    modInt.Z_TipoAssistenza__c = Cost.ModInt_TipoServ_Interv;
                                else
                                    if(evt.Z_OggTicket__c==Cost.tktOgg_SupportoApp){    //24/05/2016 - Rotatori - CRM-305 - Tolta condizione: evt.Z_TicketId__c!=null && 
                                        modInt.Z_TipoAssistenza__c = Cost.ModInt_TipoServ_SupportTel;
                                        //11-04-2012:LCoccia: Valorizzazione Numero Intervento con Numero Ticket per gli inteventi in sede
                                        //modInt.Z_Num_Intervento_Man__c = evt.Z_NumTicket__c;  //24/05/2016 - Rotatori - CRM-305 - Tolta Assegnazione
                                        //modInt.
                                    }
                                
                            }
                            else    modInt.Z_TipoAssistenza__c = Cost.ModInt_TipoServ_MessaServ;*/        

                            //31/10/2011:ABorsani: imposto il campo "tipo servizio" e "Garanzia"
                            //03/04/2012:ABorsani: modificata gestione campo "Tipo Servizio"
                            //if(evt.Z_EvtType__c == Cost.evtIntervTec) modInt.Z_TipoAssistenza__c = Cost.ModInt_TipoServ_Interv;
                            //else                                      modInt.Z_TipoAssistenza__c = Cost.ModInt_TipoServ_MessaServ;
                            
                            //system.debug('$$$ evt.Z_EvtType__c '+evt.Z_EvtType__c + ' - modInt.Z_TipoAssistenza__c '+modInt.Z_TipoAssistenza__c);
                            //24/05/2016 - Rotatori - CRM-305 - Tolta condizione: +' - evt.Z_OggTicket__c!=Cost.tktOgg_SupportoApp '+(evt.Z_OggTicket__c!=Cost.tktOgg_SupportoApp))
                            //24/05/2016 - Rotatori - CRM-305 - Tolta condizione: +' - evt.Z_TicketId__c==null '+(evt.Z_TicketId__c==null));
                            
                            //03/04/2012:ABorsani: aggiunta mappatura campo Ticket
                            //24/05/2016 - Rotatori - CRM-305 - Tolta logica
                            //if(evt.Z_TicketId__c!=null)
                            // 
                        }
                        else
                            return 'Non esiste il tipo record per il tipo intervento ['+modInt.Z_tipo_intervento__c+']. Contattare immediatamente l\'amministratore';
                } //if(e.Z_Intervento_garanzia__c==Cost.IntervInGaranzia && e.Z_EvtType__c == Cost.evtIntervTec)
                else
                    return 'La Visita/Attività non è di tipo "'+Cost.evtIntervTec+'" né "'+Cost.evtMessaInServiz+'"';
            }
        }
        catch(Exception e)
        {
            Database.rollback(sp);
            return '***Errore :'+e;
        }
    }
    
    //24/10/2011:ABorsani: creazione modulo intervento dall'elenco correlato sugli account.
    //                     L'account diventerà l'installatore solo se questi appartiene alle
    //                     macrocategorie IQ,ST,EU,VAR dell'Italia 
    webservice static String createModuloFromAccount(Id accId)
    {
        //List<String> retListVal = new List<String>(); 
        String retVal = null;
        try
        {
            DefaultCAT__c defCat = DefaultCAT__c.getInstance();
            
            //Verifico che l'account appartenga alle macrocatgorie e sia italiano
            List<Account> listAcc = [select id from Account 
                                     where id= :accId and Z_Macrocategoria__c in :defCat.FiltroMacroCAT__c.split('-') 
                                           //and BillingCountry='IT' 
                                           for update];
            
            if(listAcc.isEmpty())
                //retListVal.add('Cliente non appartenente alle macrocategorie '+
                retVal = 'Cliente non appartenente alle macrocategorie '+
                          defCat.FiltroMacroCAT__c;//+' e/o alla nazione Italia';//);
            
        }
        catch(Exception e)
        {
            //retListVal.add(SystemMessage.getWellFormedMessage(e));
            retVal = SystemMessage.getWellFormedMessage(e);
        }
        
        return retVal;
        //return retListVal;
    }
}