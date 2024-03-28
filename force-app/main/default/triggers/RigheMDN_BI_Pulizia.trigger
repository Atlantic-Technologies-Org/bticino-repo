/**
*   Autore:         Emanuele Martini
*   Data creazione: 10 Marzo 2009
*   Descrizione:    Verifica che sulla trattativa non si possano aggiungere righe MDN:
*                   1) legate allo stesso prodotto
*                   2) che appartengono alla stessa gerarchia, ad es. una macrofamiglia
*                      e una sua squadra
*
*   Batch size:     200 record per la stessa trattativa
*
*   Modifica:       10/01/2013:ABorsani: rimosso il controllo sull'unicità del prodotto
*                                   in caso di trattativa per articolo
*
**/

trigger RigheMDN_BI_Pulizia on Z_Righe_MDN__c (before insert)
{
    if(!TriggerUtilities.isDisableForUser())
    {
        //if(!VariabiliStatiche.runClonazione)
        {
            List<Z_Righe_MDN__c> newRighe = Trigger.new;

            List<Z_Righe_MDN__c> oldMacroList;
            List<Z_Righe_MDN__c> oldSquadList;
            List<Z_Righe_MDN__c> oldGrupList;
            List<Z_Righe_MDN__c> oldSottList;
            List<Z_Righe_MDN__c> oldArtList;

            Map<Id,Z_Righe_MDN__c> oldMacroMap;
            Map<Id,Z_Righe_MDN__c> oldSquadMap;
            Map<Id,Z_Righe_MDN__c> oldGrupMap;
            Map<Id,Z_Righe_MDN__c> oldSottMap;
            Map<Id,Z_Righe_MDN__c> oldArtMap;

            Map<Id,Z_Righe_MDN__c> newMacroMap = new Map<Id,Z_Righe_MDN__c>();
            Map<Id,Z_Righe_MDN__c> newSquadMap = new Map<Id,Z_Righe_MDN__c>();
            Map<Id,Z_Righe_MDN__c> newGrupMap = new Map<Id,Z_Righe_MDN__c>();
            Map<Id,Z_Righe_MDN__c> newSottMap = new Map<Id,Z_Righe_MDN__c>();
            Map<Id,Z_Righe_MDN__c> newArtMap = new Map<Id,Z_Righe_MDN__c>();


           Trattativa__c opp=[select id, Famiglia_Articolo__c
                                             from Trattativa__c
                                             where id=:newRighe.get(0).Trattativa__c];

            //BICSW294boolean isTrattArt = (opp.Z_Famiglia_Articolo__c==Cost.ARTICOLO);
            boolean isTrattArt = (opp.Famiglia_Articolo__c==Cost.ARTICOLO);

            Pulizia_Righe_MDN manager = new Pulizia_Righe_MDN(opp.Id);

            //Carico le 5 liste OLD con i prodotti già presenti nella trattativa
            oldMacroList = manager.loadRigheList(Cost.RECORD_TYPE_MACROFAMIGLIA);
            oldSquadList = manager.loadRigheList(Cost.RECORD_TYPE_SQUADRA);
            oldGrupList = manager.loadRigheList(Cost.RECORD_TYPE_GRUPPO);
            oldSottList = manager.loadRigheList(Cost.RECORD_TYPE_SOTTOGRUPPO);
            oldArtList = manager.loadRigheList(Cost.RECORD_TYPE_ARTICOLO);

            //Ricavo 5 mappe OLD tramite le 5 liste OLD impostando come key l'Id del prodotto (non l'Id della riga MDN)
            oldMacroMap = manager.loadRigheMap(oldMacroList);
            oldSquadMap = manager.loadRigheMap(oldSquadList);
            oldGrupMap = manager.loadRigheMap(oldGrupList);
            oldSottMap = manager.loadRigheMap(oldSottList);
            oldArtMap = manager.loadRigheMap(oldArtList);

            //Carico le 5 mappe NEW scorrendo le nuove righe MDN
            for(Z_Righe_MDN__c curr: newRighe){

                if(curr.Z_RecordType_prodotto__c!=null && curr.Z_RecordType_prodotto__c.equals(Cost.RECORD_TYPE_MACROFAMIGLIA))
                {
                    newMacroMap.put(curr.Z_Prodotto__c, curr);
                }else if(curr.Z_RecordType_prodotto__c!=null && curr.Z_RecordType_prodotto__c.equals(Cost.RECORD_TYPE_SQUADRA))
                {
                    newSquadMap.put(curr.Z_Prodotto__c, curr);
                }else if(curr.Z_RecordType_prodotto__c!=null && curr.Z_RecordType_prodotto__c.equals(Cost.RECORD_TYPE_GRUPPO))
                {
                    newGrupMap.put(curr.Z_Prodotto__c, curr);
                }else if(curr.Z_RecordType_prodotto__c!=null && curr.Z_RecordType_prodotto__c.equals(Cost.RECORD_TYPE_SOTTOGRUPPO))
                {
                    newSottMap.put(curr.Z_Prodotto__c, curr);
                }else if(curr.Z_RecordType_prodotto__c!=null && curr.Z_RecordType_prodotto__c.equals(Cost.RECORD_TYPE_ARTICOLO))
                {
                    newArtMap.put(curr.Z_Prodotto__c, curr);
                }
            }

            //Scorro ancora le nuove righe MDN e verifico la presenza di conflitti padre/figlio tra i prodotti
            //in inserimento. In tal caso blocco l'inserimento dei padri/figli in conflitto tramite l'addError
            //della singola riga MDN.
            for(Z_Righe_MDN__c curr: newRighe){

                if(newMacroMap.containsKey(curr.Z_Macrofamiglia__c) || newSquadMap.containsKey(curr.Z_Squadra__c) || newGrupMap.containsKey(curr.Z_Gruppo__c)){

                    curr.addError('Il prodotto '+ curr.Name +' è in conflitto con i seguenti prodotti correntemente selezionati: '
                    +(newMacroMap.get(curr.Z_Macrofamiglia__c)!=null?newMacroMap.get(curr.Z_Macrofamiglia__c).Name+' ':'')
                    +(newSquadMap.get(curr.Z_Squadra__c)!=null?newSquadMap.get(curr.Z_Squadra__c).Name+' ':'')
                    +(newGrupMap.get(curr.Z_Gruppo__c)!=null?newGrupMap.get(curr.Z_Gruppo__c).Name+' ':'')
                    +'. E\' possibile inserirne uno solo per trattativa.');

                    if(newMacroMap.containsKey(curr.Z_Macrofamiglia__c))
                        newMacroMap.get(curr.Z_Macrofamiglia__c).addError(newMacroMap.get(curr.Z_Macrofamiglia__c).Name);

                    if(newSquadMap.containsKey(curr.Z_Squadra__c))
                        newSquadMap.get(curr.Z_Squadra__c).addError(newSquadMap.get(curr.Z_Squadra__c).Name);

                    if(newGrupMap.containsKey(curr.Z_Gruppo__c))
                        newGrupMap.get(curr.Z_Gruppo__c).addError(newGrupMap.get(curr.Z_Gruppo__c).Name);
                }
            }

            //Inserisco le liste OLD inerenti il 2°,3°,4° livello della gerarchia prodotto in un'unica lista
            List<Z_Righe_MDN__c> oldRighe = new List<Z_Righe_MDN__c>();
            oldRighe.addAll(oldGrupList);
            oldRighe.addAll(oldSquadList);
            oldRighe.addAll(oldSottList);

            // Scorro la lista unificata OLD e verifico se tra i nuovi prodotti vi sono Padri di prodotti già presenti
            // nella trattativa. In tal caso blocco l'inserimento dei nuovi prodotti Padri in conflitto.
            for(Z_Righe_MDN__c curr: oldRighe){

                if(newMacroMap.containsKey(curr.Z_Macrofamiglia__c))
                    newMacroMap.get(curr.Z_Macrofamiglia__c).addError('(PADRE) Il prodotto '+newMacroMap.get(curr.Z_Macrofamiglia__c).Name+' è in conflitto con un prodotto già all\'interno della trattativa. Impossibile inserirlo.');

                if(newSquadMap.containsKey(curr.Z_Squadra__c))
                    newSquadMap.get(curr.Z_Squadra__c).addError('(PADRE) Il prodotto '+newSquadMap.get(curr.Z_Squadra__c).Name+' è in conflitto con un prodotto già all\'interno della trattativa. Impossibile inserirlo.');

                if(newGrupMap.containsKey(curr.Z_Gruppo__c))
                    newGrupMap.get(curr.Z_Gruppo__c).addError('(PADRE) Il prodotto '+newGrupMap.get(curr.Z_Gruppo__c).Name+' è in conflitto con un prodotto già all\'interno della trattativa. Impossibile inserirlo.');
            }


            // Scorro le nuove Righe MDN e verifico la presenza di prodotti già presenti nella trattativa.
            // Verifico inoltre se tra i nuovi prodotti vi sono Figli di articoli già dentro alla trattativa.
            for(Z_Righe_MDN__c curr: newRighe){

                //10/01/2013:ABorsani: il controllo per articolo viene eseguito solo se la trattativa è per articolo
                if(oldMacroMap.containsKey(curr.Z_Prodotto__c) || oldSquadMap.containsKey(curr.Z_Prodotto__c) || oldGrupMap.containsKey(curr.Z_Prodotto__c)
                   //|| oldSottMap.containsKey(curr.Z_Prodotto__c) || oldArtMap.containsKey(curr.Z_Prodotto__c))
                   || oldSottMap.containsKey(curr.Z_Prodotto__c) || (!isTrattArt && oldArtMap.containsKey(curr.Z_Prodotto__c)))

                    curr.addError('Il prodotto '+ curr.Name +' è già presente all\'interno della trattativa. Impossibile inserirlo nuovamente.');

                else if(oldMacroMap.containsKey(curr.Z_Macrofamiglia__c) || oldSquadMap.containsKey(curr.Z_Squadra__c) || oldGrupMap.containsKey(curr.Z_Gruppo__c))
                    curr.addError('(FIGLIO) Il prodotto '+ curr.Name +' è in conflitto con un prodotto già all\'interno della trattativa. Impossibile inserirlo.');
            }
        }
    }else
        System.debug('[BIC] TRIGGER BLOCCATO: utente inabilitato.');

}