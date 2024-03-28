/**
*   Autore:         Emanuele Martini
*   Data creazione: 9 Aprile 2009
*   Descrizione:
*       - completa le informazioni degli Articoli MO: prezzo listino RR, Sconto MO, Riga MDN correlata
*       - pulizia: impedisce l'inserimento di articoli o squadre non attivi o non abilitati all'MDN.
*       - Aggrega per Squadra
* 
*   Modifica:       28/09/2012:ABorsani: il recupero della scontistica avviene ora tramite WS   
*
**/

trigger ArticoliMO_BI_AggregazionePulizia on Z_Articoli_MO__c (before insert) 
{
    
    try
    {      
        if(!TriggerUtilities.isDisableForUser()) 
        {
            if(!VariabiliStatiche.runSelMO_Articoli && !VariabiliStatiche.runClonazione && !VariabiliStatiche.runSelezioneArticoliMO)
            {
                List<Z_Articoli_MO__c> listArticoli = Trigger.new;
                Map<Id,Z_Articoli_MO__c> mapArticoli = new Map<Id,Z_Articoli_MO__c>();
                
                for(Z_Articoli_MO__c art: listArticoli)
                    mapArticoli.put(art.Z_Prodotto__c,art);
                    
                Trattativa__c trattativa = [Select Id, Name, Tipo_Trattativa__c, Canale__c, Famiglia_Articolo__c, GG_Punto_Vendita__c, Sede_Invio_MO_NC__c,
                                                    Cliente__c, OwnerId
                                            From Trattativa__c
                                            Where Id=:listArticoli.get(0).Trattativa__c limit 1];
                
                //Sulla base dei nuovi prodotti da inserire nella trattativa ricerco i soli attivi e abilitati all'MDN
                Map<Id, Product2> infoProdotto = new Map<Id,Product2>();
                
                for(List<Product2> p: [Select Z_Selezionato__c, Z_Sconto_listino_GG__c, Z_MDN__c, Z_Sottogruppo__c, RecordTypeId, Z_Quantit_confezione__c, ProductCode,
                                                Name, Z_Macrofamiglia__c, IsActive, Id, Z_Gruppo__c, Z_Squadra__c, Description, Z_Costo_produzione__c,
                                                Z_Macrofamiglia__r.Z_Sconto_MO__c, Z_Sottogruppo__r.Z_Sconto_listino_GG__c,Z_QtaMinAcq__c,
                                                (Select Id, Pricebook2Id, Product2Id, UnitPrice, IsActive
                                                From PricebookEntries
                                                Where Pricebook2.Name like :Cost.LISTINO_RR+'%' and
                                                        IsActive=true and
                                                        Pricebook2.IsActive=true)
                                        From Product2
                                        Where Id IN (Select Product2Id
                                                        From PricebookEntry
                                                        Where (Pricebook2.Name like :Cost.LISTINO_RR+'%' and Pricebook2.IsActive=true) and
                                                                IsActive=true and
                                                                Product2.IsActive=true and
                                                                (Product2.Z_MDN__c includes (:trattativa.Tipo_Trattativa__c) or
                                                                    Product2.Z_Sottogruppo__r.Z_MDN__c includes (:trattativa.Tipo_Trattativa__c))
                                                                and Product2.Id IN :mapArticoli.keySet())
                                        Order by Name])
                {
                    infoProdotto.putAll(p);
                }
                
                
                List<Z_Righe_MDN__c> righe = [Select Id, Z_Prodotto__c, Z_Fatt_Target_Famiglia__c
                                                From Z_Righe_MDN__c
                                                Where Trattativa__c=:trattativa.Id];
                
                Map<Id,Z_Righe_MDN__c> mapRighe = new Map<Id,Z_Righe_MDN__c>();
                
                for(Z_Righe_MDN__c riga: righe)
                    mapRighe.put(riga.Z_Prodotto__c, riga);
        
        
                
                Map<Id,Id> articOrfani = new Map<Id,Id>();
                Map<Id,Z_Righe_MDN__c> newSquadre = new Map<Id,Z_Righe_MDN__c>();
                
                for(Z_Articoli_MO__c newArt: listArticoli)
                {
                    //Se l'articolo è abilitato all'MDN e Attivo viene correttamente inserito,
                    //altrimenti viene abbinato ad un errore.
                    if(infoProdotto.containsKey(newArt.Z_Prodotto__c))
                    {
                        if(!mapRighe.containsKey(infoProdotto.get(newArt.Z_Prodotto__c).Z_Squadra__c))
                        {
                            articOrfani.put(newArt.Z_Prodotto__c,infoProdotto.get(newArt.Z_Prodotto__c).Z_Squadra__c);
                            newSquadre.put(infoProdotto.get(newArt.Z_Prodotto__c).Z_Squadra__c, new Z_Righe_MDN__c(Z_Prodotto__c=infoProdotto.get(newArt.Z_Prodotto__c).Z_Squadra__c));
                        }else
                        {
                            newArt.Name = infoProdotto.get(newArt.Z_Prodotto__c).ProductCode;
                            newArt.Z_Prezzo_listino_RR__c = infoProdotto.get(newArt.Z_Prodotto__c).PricebookEntries[0].UnitPrice;
                            newArt.Z_Righe_MDN__c = mapRighe.get(infoProdotto.get(newArt.Z_Prodotto__c).Z_Squadra__c).Id;
                            newArt.Z_ScontoMO__c = infoProdotto.get(newArt.Z_Prodotto__c).Z_Macrofamiglia__r.Z_Sconto_MO__c;
                        }
                    }
                    else
                    {
                        system.debug('###MIRKO RIGA 92');
                        newArt.addError('Articolo '+newArt.Z_Prodotto__c+' non abilitato alla trattativa o non presente all\'interno del listino RR.');
                    }
                }
                
                //estraggo le info delle nuove Squadre da inserire tra le righe MDN (le sole abilitate all'MDN)
                //18/04/2017:ABorsani:aggiunto campo Z_QtaMinAcq__c per CRM-650: Variazione flusso vs esic trattativa prezzo netto 10 
                //                    aggiunto campo Z_CostoPDB__c
                Map<Id, Product2> infoSquadra = new Map<Id, Product2>([Select Z_Selezionato__c, Z_Sconto_listino_GG__c, Z_MDN__c, Z_Sottogruppo__c, RecordTypeId, Z_Quantit_confezione__c,
                                                                                ProductCode, Name, Z_Macrofamiglia__c, IsActive, Id, Z_Gruppo__c, Z_Squadra__c, Description,
                                                                                Z_Costo_produzione__c, RecordType.Name, Z_CostoPDB__c, Z_QtaMinAcq__c,
                                                                                (Select Id, Pricebook2.Name, Pricebook2Id, Product2Id, UnitPrice, IsActive
                                                                                    From PricebookEntries
                                                                                    Where (Pricebook2.Name like :Cost.LISTINO_RR+'%' or Pricebook2.Name like :Cost.LISTINO_GG+'%') and
                                                                                            IsActive=true) 
                                                                        From Product2
                                                                        Where Z_MDN__c includes (:trattativa.Tipo_Trattativa__c) and Id IN :newSquadre.keySet() and IsActive=true]);
                
                for(Z_Righe_MDN__c curr: newSquadre.values())
                {
                    //infoSquadra contiene curr solo se la Squadra è abilitata alla trattativa
                    if(infoSquadra.containsKey(curr.Z_Prodotto__c))
                        newSquadre.put(curr.Z_Prodotto__c,RigheMDN_Manager.createRigaMDN(infoSquadra.get(curr.Z_Prodotto__c), trattativa));
                    else
                        newSquadre.remove(curr.Z_Prodotto__c);
                }
                
                insert newSquadre.values();
                
                for(Z_Articoli_MO__c newArt: listArticoli)
                    if(articOrfani.containsKey(newArt.Z_Prodotto__c) && newSquadre.containsKey(articOrfani.get(newArt.Z_prodotto__c)))
                    {   
                        newArt.Name = infoProdotto.get(newArt.Z_Prodotto__c).ProductCode;
                        newArt.Z_Prezzo_listino_RR__c = infoProdotto.get(newArt.Z_Prodotto__c).PricebookEntries[0].UnitPrice;
                        newArt.Z_Righe_MDN__c = newSquadre.get(articOrfani.get(newArt.Z_prodotto__c)).Id;
                        newArt.Z_ScontoMO__c = infoProdotto.get(newArt.Z_Prodotto__c).Z_Macrofamiglia__r.Z_Sconto_MO__c;
                        newArt.Z_Scost_Listini__c = infoProdotto.get(newArt.Z_Prodotto__c).Z_Sottogruppo__r.Z_Sconto_listino_GG__c;
                    }else if(articOrfani.containsKey(newArt.Z_Prodotto__c) && !newSquadre.containsKey(articOrfani.get(newArt.Z_prodotto__c)))
                    {
                        newArt.addError('La Squadra dell\'articolo '+newArt.Z_Prodotto__c+' non è abilitata alla MDN corrente.');
                    }
            }else if(!VariabiliStatiche.runSelMO_Articoli && !VariabiliStatiche.runClonazione && VariabiliStatiche.runSelezioneArticoliMO)
            {
                
                //Cerco la Riga MDN di appoggio alla quale associare tutti gli Articoli MO inseriti direttamente
                //ABorsani 21/07/2010:commentata perchè la ricerca viene effettuata su un campo NON indicizzato su un oggetto con un numero di righe
                // superiore a 100 mila unità
                //Id idRigaMDN_diSistema = [Select Id from Z_Righe_MDN__c Where Z_Record_di_sistema__c=true limit 1].Id;
                Id idRigaMDN_diSistema = [Select Id
                                            from Z_Righe_MDN__c
                                            Where name like 'Record di sistema (NON CANCELLARE)' limit 1].Id;

                List<Z_Articoli_MO__c> listArticoli = Trigger.new;
                Map<Id,Z_Articoli_MO__c> mapArticoli = new Map<Id,Z_Articoli_MO__c>();
                
                for(Z_Articoli_MO__c art: listArticoli)
                    mapArticoli.put(art.Z_Prodotto__c,art);
                    
                 
                //Sulla base dei nuovi prodotti da inserire nella trattativa ricerco i soli attivi (anche se non abilitati all'MDN)
                Map<Id, Product2> infoProdotto = new Map<Id,Product2>();
                for(List<Product2> p: [Select Z_Selezionato__c, Z_Sconto_listino_GG__c, Z_MDN__c, Z_Sottogruppo__c, RecordTypeId, Z_Quantit_confezione__c, ProductCode,
                                                Name, Z_Macrofamiglia__c, IsActive, Id, Z_Gruppo__c, Z_Squadra__c, Description, Z_Costo_produzione__c,
                                                Z_Macrofamiglia__r.Z_Sconto_MO__c, Z_Sottogruppo__r.Z_Sconto_listino_GG__c,
                                                (Select Id, Pricebook2Id, Product2Id, UnitPrice, IsActive
                                                From PricebookEntries
                                                Where Pricebook2.Name like :Cost.LISTINO_RR+'%' and
                                                        Pricebook2.IsActive=true and
                                                        IsActive=true)
                                        From Product2
                                        Where Id IN (Select Product2Id
                                                    From PricebookEntry
                                                    Where (Pricebook2.Name like :Cost.LISTINO_RR+'%' and Pricebook2.IsActive=true) and
                                                            IsActive=true and
                                                            Product2.IsActive=true and
                                                            Product2.Id IN :mapArticoli.keySet())
                                        Order by Name])
                    infoProdotto.putAll(p);
                
                               
                
                for(Z_Articoli_MO__c newArt: listArticoli)
                {
                    //Se l'articolo è Attivo viene correttamente inserito, altrimenti viene abbinato ad un errore.
                    if(infoProdotto.containsKey(newArt.Z_Prodotto__c))
                    {
                        newArt.Name = infoProdotto.get(newArt.Z_Prodotto__c).ProductCode;
                        newArt.Z_Prezzo_listino_RR__c = infoProdotto.get(newArt.Z_Prodotto__c).PricebookEntries[0].UnitPrice;
                        newArt.Z_Righe_MDN__c = idRigaMDN_diSistema;
                        newArt.Z_ScontoMO__c = infoProdotto.get(newArt.Z_Prodotto__c).Z_Macrofamiglia__r.Z_Sconto_MO__c;
                        newArt.Z_Articolo_solo_omaggio__c = true;
                        //newArt.Z_ScontoGG_App__c = scontMap.get(infoProdotto.get(newArt.Z_Prodotto__c).Z_Sottogruppo__c)!=null?
                        //                                          scontMap.get(infoProdotto.get(newArt.Z_Prodotto__c).Z_Sottogruppo__c).Z_Sconto__c:0;
                        newArt.Z_Scost_Listini__c = infoProdotto.get(newArt.Z_Prodotto__c).Z_Sottogruppo__r.Z_Sconto_listino_GG__c;
                    }else
                        newArt.addError('Articolo '+newArt.Z_Prodotto__c+' non presente all\'interno del listino RR.');
                }
            }else if(VariabiliStatiche.runClonazione)
            {
                List<Z_Articoli_MO__c> listArticoli = Trigger.new;
                system.debug('listArticoli : '+listArticoli);
                Map<Id,Z_Articoli_MO__c> mapArticoli = new Map<Id,Z_Articoli_MO__c>();
                
                for(Z_Articoli_MO__c art: listArticoli)
                    mapArticoli.put(art.Z_Prodotto__c,art);
                    
                Trattativa__c trattativa = [Select Id, Name, Tipo_Trattativa__c, Canale__c, Famiglia_Articolo__c, GG_Punto_Vendita__c, Sede_Invio_MO_NC__c,
                                                    Cliente__c, OwnerId
                                            From Trattativa__c
                                            Where Id=:listArticoli.get(0).Trattativa__c limit 1];
                
                //Sulla base dei nuovi prodotti da inserire nella trattativa ricerco i soli attivi e abilitati all'MDN
                Map<Id, Product2> infoProdotto = new Map<Id,Product2>();
                for(List<Product2> p: [Select Z_Selezionato__c, Z_Sconto_listino_GG__c, Z_MDN__c, Z_Sottogruppo__c, RecordTypeId, Z_Quantit_confezione__c, ProductCode,
                                                Name, Z_Macrofamiglia__c, IsActive, Id, Z_Gruppo__c, Z_Squadra__c, Description, Z_Costo_produzione__c,
                                                Z_Macrofamiglia__r.Z_Sconto_MO__c, Z_Sottogruppo__r.Z_Sconto_listino_GG__c,
                                                (Select Id, Pricebook2Id, Product2Id, UnitPrice, IsActive
                                                    From PricebookEntries
                                                    Where Pricebook2.Name like :Cost.LISTINO_RR+'%' and
                                                            IsActive=true and
                                                            Pricebook2.IsActive=true)
                                        From Product2
                                        Where Id IN (Select Product2Id
                                                    From PricebookEntry
                                                    Where (Pricebook2.Name like :Cost.LISTINO_RR+'%' and  Pricebook2.IsActive=true) and
                                                            IsActive=true and
                                                            Product2.IsActive=true and
                                                            (Product2.Z_MDN__c includes (:trattativa.Tipo_Trattativa__c) or 
                                                             Product2.Z_Sottogruppo__r.Z_MDN__c includes (:trattativa.Tipo_Trattativa__c)) and
                                                             Product2.Id IN :mapArticoli.keySet())
                                        Order by Name])
                {
                    infoProdotto.putAll(p);
                }
                
                
                List<Z_Righe_MDN__c> righe = [Select Id, Z_Prodotto__c, Z_Fatt_Target_Famiglia__c
                                                From Z_Righe_MDN__c
                                                Where Trattativa__c=:trattativa.Id];
                
                Map<Id,Z_Righe_MDN__c> mapRighe = new Map<Id,Z_Righe_MDN__c>();
                
                for(Z_Righe_MDN__c riga: righe)
                    mapRighe.put(riga.Z_Prodotto__c, riga);
        
                Map<Id,Id> articOrfani = new Map<Id,Id>();
                Map<Id,Z_Righe_MDN__c> newSquadre = new Map<Id,Z_Righe_MDN__c>();
                
                for(Z_Articoli_MO__c newArt: listArticoli)
                {
                    
                    //Se l'articolo è abilitato all'MDN e Attivo viene correttamente inserito,
                    //altrimenti viene abbinato ad un errore.
                    if(infoProdotto.containsKey(newArt.Z_Prodotto__c))
                    {
                        //Se l'articolo fa ancora parte della Squadra presente come Riga
                        if(mapRighe.containsKey(infoProdotto.get(newArt.Z_Prodotto__c).Z_Squadra__c))
                        {
                            newArt.Name = infoProdotto.get(newArt.Z_Prodotto__c).ProductCode;
                            newArt.Z_Prezzo_listino_RR__c = infoProdotto.get(newArt.Z_Prodotto__c).PricebookEntries[0].UnitPrice;
                            newArt.Z_Righe_MDN__c = mapRighe.get(infoProdotto.get(newArt.Z_Prodotto__c).Z_Squadra__c).Id;
                            newArt.Z_ScontoMO__c = infoProdotto.get(newArt.Z_Prodotto__c).Z_Macrofamiglia__r.Z_Sconto_MO__c;
                        }else
                        {
                            system.debug('loadPreventivoException');
                            throw new loadPreventivoException('');
                        }
                    }else
                    {
                        system.debug('###MIRKO RIGA 258');
                        newArt.addError('Articolo '+newArt.Z_Prodotto__c+' non abilitato alla trattativa o non presente all\'interno del listino RR.');
                    }
                }
                
                for(Z_Articoli_MO__c newArt: listArticoli)
                    if(articOrfani.containsKey(newArt.Z_Prodotto__c) && newSquadre.containsKey(articOrfani.get(newArt.Z_prodotto__c)))
                    {   
                        newArt.Name = infoProdotto.get(newArt.Z_Prodotto__c).ProductCode;
                        newArt.Z_Prezzo_listino_RR__c = infoProdotto.get(newArt.Z_Prodotto__c).PricebookEntries[0].UnitPrice;
                        newArt.Z_Righe_MDN__c = newSquadre.get(articOrfani.get(newArt.Z_prodotto__c)).Id;
                        newArt.Z_ScontoMO__c = infoProdotto.get(newArt.Z_Prodotto__c).Z_Macrofamiglia__r.Z_Sconto_MO__c;
                        newArt.Z_Scost_Listini__c = infoProdotto.get(newArt.Z_Prodotto__c).Z_Sottogruppo__r.Z_Sconto_listino_GG__c;
                    }else if(articOrfani.containsKey(newArt.Z_Prodotto__c) && !newSquadre.containsKey(articOrfani.get(newArt.Z_prodotto__c)))
                    {
                        newArt.addError('La Squadra dell\'articolo '+newArt.Z_Prodotto__c+' non è abilitata alla MDN corrente.');
                    }
            }
        }
    }catch(loadPreventivoException e)
    {
         for(Z_Articoli_MO__c newArt: Trigger.new)
         {
            newArt.addError('Alcuni Articoli importati da preventivo sono stati spostati sotto altre Squadre. Ciò non permette la clonazione della trattativa.');
         } 
    }catch(Exception e)
    {
        System.assert(false,SystemMessage.getErrorString('ArticoliMO_BI_AggregazionePulizia',e));
    }
}