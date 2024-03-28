public class UtilPreventivo {


    public static void calcolaPrezziRighePreventivo(Set<Id> setIdRiga){
        system.debug('##MIRKOSIMONE::UtilPreventivo.calcolaPrezziRighePreventivo::INIZIO');
        if(setIdRiga.isEmpty()){return;}
		Set<Id> listPbs = new Set<Id>();
        Set<Id> listEstList = new Set<Id>();
        Z_Listino__c estListinoFornit = new Z_Listino__c();
        Pricebook2 pbFornit = new Pricebook2();
        Boolean  isListinoGG = false;
        Prodotto__c prodCs = Prodotto__c.getInstance();
        String prodottoVariante = prodCS.TipoProdVariante__c; //recupero custom setting della family variante

        Map<Id,Boolean> mapListinoGG = new Map<Id,Boolean>();
        Map<Id,PriceBook2> mapIdRigaPriceBookForn = new Map<Id,PriceBook2>();
        Map<Id,Z_Listino__c> mapIdRigaListinoFornitori = new Map<Id,Z_Listino__c>();
        Map<Id,Z_Listino__c> mapIdRigaListino = new Map<Id,Z_Listino__c>();
        Map<Id,String> mapIdRigaIdListino = new Map<Id,String>();
        Map<Id,Set<Id>> mapIdRigaListEstList = new Map<Id,Set<Id>>();
        Map<Id,Set<Id>> mapIdRigalistPbs = new Map<Id,Set<Id>>();

        Map<Id,String> mapIdRigaIdProdotto = new Map<Id,String>();
        Set<String> setIdProdotto = new Set<String>();
        List<Z_RigaOfferta__c> listRigheOfferta = new List<Z_RigaOfferta__c>();
        List<Z_RigaOfferta__c> listRigheOffertaVar = new List<Z_RigaOfferta__c>();

                List<Z_RigaOfferta__c> listRigheOffertaAll =
            [SELECT Id,Importato__c,Z_Offerta__c,Z_Prodotto__c,Z_Costo_PDB__c,Z_Costo_PDB_Group__c,Z_PrezzoVendita__c,Z_ProductFamily__c,
                    //,Z_Offerta__r.Z_Richiesta_Preventivo__r.Z_VenditaDiretta__c,
            Z_Offerta__r.Z_Listino__c,Z_Offerta__r.Z_Tipo__c,Z_Offerta__r.Z_ListinoGG__c,Z_PrezzoListinoFisso__c,Z_ListinoGG_Var__c,Z_Offerta__r.Z_Variante_Quadri__c,Z_PrezzoListino__c,
            Z_Offerta__r.Z_Listino__r.Name,Z_Offerta__r.Z_Listino__r.Z_Listino__c,Z_ListinoGG_Fisso__c,Z_Costo__c,Z_Prezzo_GG_Commerciale__c,
            Z_PrezzoCommerciale__c,Z_Offerta__r.Z_Listino__r.Z_Listino_GG_Correlato__c,Z_PrezzoUnitarioVariabile__c,Z_Sconto__c,Z_ScontoCommerciale__c,
            Z_Offerta__r.Z_ListinoGG__r.Z_Listino__c
            FROM Z_RigaOfferta__c WHERE Id IN:setIdRiga /*AND Z_Offerta__r.Z_Variante_Quadri__c = false*/]; // BICSWT-754 gestione in insert anche delle varianti quadri

            // BICSWT-754 gestione in insert anche delle varianti quadri
            for(Z_RigaOfferta__c riga : listRigheOffertaAll){
                if(riga.Z_Offerta__r.Z_Variante_Quadri__c){
                    listRigheOffertaVar.add(riga);
                } else {
                    listRigheOfferta.add(riga);
                }
            }


        for(Z_RigaOfferta__c myRiga: listRigheOfferta){
			listPbs = new Set<Id>();
			listEstList = new Set<Id>();
			mapIdRigaIdProdotto.put(myRiga.Id,myRiga.Z_Prodotto__c);
            setIdProdotto.add(myRiga.Z_Prodotto__c);
            mapListinoGG.put(myRiga.Id,false);
            if(string.isNotBlank(myRiga.Z_Offerta__c) && string.isNotBlank(myRiga.Z_Offerta__r.Z_Listino__c) && myRiga.Z_Offerta__r.Z_Listino__r.Name.startsWith(Cost.Listino_GG)){ mapListinoGG.put(myRiga.Id,true);
         	}

			//listino RR estensione
			if(string.isNotBlank(myRiga.Z_Offerta__r.Z_Listino__c)){
				listEstList.add(myRiga.Z_Offerta__r.Z_Listino__c);
				mapIdRigaListEstList.put(myRiga.Id,listEstList);
			}
            //listino RR pricebook
			if(string.isNotBlank(myRiga.Z_Offerta__r.Z_Listino__r.Z_Listino__c)){
				listPbs.add(myRiga.Z_Offerta__r.Z_Listino__r.Z_Listino__c);
				mapIdRigalistPbs.put(myRiga.Id,listPbs);
			}

			//listino GG estensione
			if(string.isNotBlank(myRiga.Z_Offerta__r.Z_ListinoGG__c)){
				listEstList.add(myRiga.Z_Offerta__r.Z_ListinoGG__c);
				mapIdRigaListEstList.put(myRiga.Id,listEstList);
			}
            //listino GG Pricebook
			if(string.isNotBlank(myRiga.Z_Offerta__r.Z_ListinoGG__r.Z_Listino__c)){
                listPbs.add(myRiga.Z_Offerta__r.Z_ListinoGG__r.Z_Listino__c);
                mapIdRigalistPbs.put(myRiga.Id,listPbs);
			}


        }


        List<Pricebook2> listStdGG = [SELECT Id FROM Pricebook2 WHERE Id IN: mapIdRigaIdListino.values()];
        for(Z_RigaOfferta__c myRiga: listRigheOfferta){
            for(Pricebook2 myPriceBook: listStdGG){
                if(myPriceBook.Id == mapIdRigaIdListino.get(myRiga.Id)){
                    (mapIdRigalistPbs.get(myRiga.Id)).add(myPriceBook.Id);
                    (mapIdRigaListEstList.get(myRiga.Id)).add(mapIdRigaIdListino.get(myRiga.Id));
                }
            }
        }

        List<Pricebook2> listPbFornitori = [SELECT Id,Name FROM Pricebook2 WHERE Name LIKE: prodCS.Z_ListFornitori__c];
        List<Z_Listino__c> listEstListFornit = new List<Z_Listino__c>();

        if(!listPbFornitori.isEmpty()){

			listEstListFornit = [SELECT Id FROM Z_Listino__c WHERE Z_Listino__c=:listPbFornitori[0].Id];
            //pbFornit = listEstListFornit[0];
        }

        for(Z_RigaOfferta__c myRiga: listRigheOfferta){
            if(!listPbFornitori.isEmpty()){
                (mapIdRigalistPbs.get(myRiga.Id)).add(listPbFornitori[0].Id);
                mapIdRigaPriceBookForn.put(myRiga.Id,listPbFornitori[0]);
            }
            if(!listEstListFornit.isEmpty()){(mapIdRigaListEstList.get(myRiga.Id)).add(listEstListFornit[0].Id); mapIdRigaListinoFornitori.put(myRiga.Id,listEstListFornit[0]);
            }
        }
        System.debug('myRiga debug latrap pricebook ' + mapIdRigalistPbs);
        List<Product2> listProd =
                [SELECT Id,Z_Costo_produzione__c,ProductCode,Z_NON_BT_LG__c,Z_CostoPDB__c,Z_Costo_PDB_Group__c,
                (Select UnitPrice,Pricebook2.Name,Pricebook2Id From PricebookEntries Where /*Pricebook2Id in :listPbs and */isActive=true),
                (Select Z_PrezzoVariabile__c,Z_Listino__r.Name,Z_Listino__c From Estensioni_prezzi_prodotti__r/* where Z_Listino__c in :listEstList*/)
                FROM Product2 WHERE Id IN :setIdProdotto AND isActive = true ORDER BY ProductCode];

        for(Z_RigaOfferta__c myRiga: listRigheOfferta){
            for(Product2 prod: listProd){

                if(prod.Id == mapIdRigaIdProdotto.get(myRiga.Id)){
                    system.debug('myRiga debug latrap, trovato prodotto ' + prod.Id + ' ' + myRiga.Id);

                    //myRiga.Z_Quantity__c = quantityProd.get(prod.Id);
                    myRiga.Z_Costo_PDB__c = prod.Z_CostoPDB__c;
                    myRiga.Z_Costo_PDB_Group__c = prod.Z_Costo_PDB_Group__c;
                    if(myRiga.Z_Costo__c==null){
                        myRiga.Z_Costo__c = prod.Z_Costo_produzione__c;
                    }
                    //if(!prod.PriceBookEntries.isEmpty()){
                    for(PriceBookEntry pbe:prod.PriceBookEntries){

                        if(!mapIdRigalistPbs.isEmpty() && (mapIdRigalistPbs.get(myRiga.Id)).contains(pbe.Pricebook2Id)){
                            system.debug('myRiga debug latrap, trovato pricebook!');
                            if(!prod.Z_NON_BT_LG__c){
                                system.debug('myRiga debug latrap, trovato Z_NON_BT_LG__c!');
                                if(!pbe.Pricebook2.Name.startsWith(Cost.LISTINO_GG) &&( mapIdRigaPriceBookForn.get(myRiga.Id)==null || (mapIdRigaPriceBookForn.get(myRiga.Id)!=null && pbe.Pricebook2Id!=(mapIdRigaPriceBookForn.get(myRiga.Id)).Id)))
                                {
                                    myRiga.Z_PrezzoListinoFisso__c = pbe.UnitPrice;
                                    system.debug('##MIRKOSIMONE::1myRiga.Z_PrezzoVendita__c1::'+myRiga.Z_PrezzoVendita__c);
                                    system.debug('##MIRKOSIMONE::1myRiga.Z_PrezzoCommerciale__c1::'+myRiga.Z_PrezzoCommerciale__c);

                                    if(myRiga.Importato__c){
                                        if(myRiga.Z_PrezzoVendita__c == null || myRiga.Z_PrezzoVendita__c==0){
                                                myRiga.Z_PrezzoVendita__c = pbe.UnitPrice;
                                                myRiga.Z_PrezzoCommerciale__c = pbe.UnitPrice;}
                                        else {
                                            myRiga.Z_PrezzoCommerciale__c = myRiga.Z_PrezzoVendita__c;
                                        }
                                    } else {
                                        if(myRiga.Z_PrezzoVendita__c == null || myRiga.Z_PrezzoVendita__c==0){
                                            myRiga.Z_PrezzoVendita__c = myRiga.Z_PrezzoListinoFisso__c;
                                            myRiga.Z_PrezzoCommerciale__c = myRiga.Z_PrezzoListinoFisso__c;
                                        }

                                    }


                                    system.debug('##MIRKOSIMONE::1myRiga.Z_PrezzoVendita__c2::'+myRiga.Z_PrezzoVendita__c);
                                    system.debug('##MIRKOSIMONE::1myRiga.Z_PrezzoCommerciale__c2::'+myRiga.Z_PrezzoCommerciale__c);
                                    //myRiga.Z_PrezzoCommerciale__c = pbe.UnitPrice;//AGGIUNTO PER PREZZO COMMERCIALE
                                }
                                else if(pbe.Pricebook2.Name.startsWith(Cost.LISTINO_GG)){myRiga.Z_ListinoGG_Fisso__c = pbe.UnitPrice; }
                            }
                            else{
                                if(pbe.Pricebook2Id==(mapIdRigaPriceBookForn.get(myRiga.Id)).Id){
                                    system.debug('##MIRKOSIMONE::2myRiga.Z_PrezzoVendita__c1::'+myRiga.Z_PrezzoVendita__c);
                                    system.debug('##MIRKOSIMONE::2myRiga.Z_PrezzoCommerciale__c1::'+myRiga.Z_PrezzoCommerciale__c);
                                    myRiga.Z_PrezzoListinoFisso__c = pbe.UnitPrice;

                                    if(myRiga.Importato__c){
                                        if(myRiga.Z_PrezzoVendita__c == null || myRiga.Z_PrezzoVendita__c==0){
                                                myRiga.Z_PrezzoVendita__c = pbe.UnitPrice;
                                                myRiga.Z_PrezzoCommerciale__c = pbe.UnitPrice;}
                                        else {
                                            myRiga.Z_PrezzoCommerciale__c = myRiga.Z_PrezzoVendita__c;
                                        }
                                    } else {
                                        if(myRiga.Z_PrezzoVendita__c == null || myRiga.Z_PrezzoVendita__c==0){
                                            myRiga.Z_PrezzoVendita__c = myRiga.Z_PrezzoListinoFisso__c;
                                            myRiga.Z_PrezzoCommerciale__c = myRiga.Z_PrezzoListinoFisso__c;
                                        }

                                    }

                                    system.debug('##MIRKOSIMONE::2myRiga.Z_PrezzoVendita__c2::'+myRiga.Z_PrezzoVendita__c);
                                    system.debug('##MIRKOSIMONE::2myRiga.Z_PrezzoCommerciale__c2::'+myRiga.Z_PrezzoCommerciale__c);
                                    //myRiga.Z_PrezzoCommerciale__c = pbe.UnitPrice;//AGGIUNTO PER PREZZO COMMERCIALE
                                } else if(pbe.Pricebook2.Name.startsWith(Cost.LISTINO_GG)){ myRiga.Z_ListinoGG_Fisso__c = pbe.UnitPrice;}
                            }
                        }
                    }

                    //}//if(!prod.PriceBookEntries.isEmpty())
                    if(myRiga.Z_PrezzoListinoFisso__c==null) myRiga.Z_NoPrezzoListino__c = true;
                    if(myRiga.Z_ListinoGG_Fisso__c==null) myRiga.Z_NoPrezzoListinoGG__c = true;

                    //if(!prod.Estensioni_prezzi_prodotti__r.isEmpty()){
                    for(Z_PriceBookEntry__c pbeEx:prod.Estensioni_prezzi_prodotti__r){
                        if(!mapIdRigaListEstList.isEmpty() && (mapIdRigaListEstList.get(myRiga.Id)).contains(pbeEx.Z_Listino__c)){
                            if(!prod.Z_NON_BT_LG__c){
                                if(!pbeEx.Z_Listino__r.Name.startsWith(Cost.LISTINO_GG) &&
                                    (
                                        mapIdRigaListinoFornitori.get(myRiga.Id)==null ||
                                        (mapIdRigaListinoFornitori.get(myRiga.Id)!=null &&
                                            pbeEx.Z_Listino__c!=(mapIdRigaListinoFornitori.get(myRiga.Id)).Id))
                                    )
                                    myRiga.Z_PrezzoUnitarioVariabile__c = pbeEx.Z_PrezzoVariabile__c;
                                else if(pbeEx.Z_Listino__r.Name.startsWith(Cost.LISTINO_GG))
                                    myRiga.Z_ListinoGG_Var__c = pbeEx.Z_PrezzoVariabile__c;
                            }
                            else{
                                if(pbeEx.Z_Listino__c==(mapIdRigaListinoFornitori.get(myRiga.Id)).Id)
                                    myRiga.Z_PrezzoUnitarioVariabile__c = pbeEx.Z_PrezzoVariabile__c;   //Prezzo del listino fornitori
                                else if(pbeEx.Z_Listino__r.Name.startsWith(Cost.LISTINO_GG))
                                    myRiga.Z_ListinoGG_Var__c = pbeEx.Z_PrezzoVariabile__c;         //Prezzo del listino GG
                            }
                        }
                    }
                    //}//if(!prod.Estensioni_prezzi_prodotti__r.isEmpty())
                    // BICSWT-754 gestione in insert anche delle varianti quadri
                    if(myRiga.Z_ProductFamily__c == prodottoVariante && !VariabiliStatiche.setIdVarianti.contains(myRiga.Id)){
                        myRiga.Z_PrezzoVendita__c     = myRiga.Z_PrezzoListino__c * (1-(Util_decimal.getFieldValue(myRiga.Z_Sconto__c)/100));
                        myRiga.Z_PrezzoCommerciale__c   = myRiga.Z_PrezzoListino__c * (1-(Util_decimal.getFieldValue(myRiga.Z_ScontoCommerciale__c)/100));
                        VariabiliStatiche.setIdVarianti.add(myRiga.Id);
                    }
                }//Mappa idRigaIdProdotto
            }// for prodotti
        }//for offerta

        // BICSWT-754 gestione in insert anche delle varianti quadri
        if(listRigheOffertaVar.size()>0){
            //Identificazione righe offerta delle offerte varianti
            for(Z_RigaOfferta__c rigaOff: listRigheOffertaVar){

                if(!VariabiliStatiche.setIdVarianti.contains(rigaOff.Id)){
                    rigaOff.Z_PrezzoVendita__c     = rigaOff.Z_PrezzoListino__c * (1-(Util_decimal.getFieldValue(rigaOff.Z_Sconto__c)/100));
                    rigaOff.Z_PrezzoCommerciale__c   = rigaOff.Z_PrezzoListino__c * (1-(Util_decimal.getFieldValue(rigaOff.Z_ScontoCommerciale__c)/100));
                    VariabiliStatiche.setIdVarianti.add(rigaOff.Id);
                }

            }
            listRigheOfferta.addAll(listRigheOffertaVar);
        }


        if(!listRigheOfferta.isEmpty()){
            update listRigheOfferta;
        }
        system.debug('##MIRKOSIMONE::UtilPreventivo.calcolaPrezziRighePreventivo::FINE');
    }
    public static Boolean saveRighePreventivo(List<Product2> productList, Z_Gruppo_offerta__c selectedGroup, Id recordId){
        try {
            Z_Offerta__c off = [SELECT Id,Z_Listino__c, Z_Tipo__c,
                //Z_Richiesta_Preventivo__r.Z_VenditaDiretta__c, /*Dario Buitta 2023-09-08 Pulizia
                Z_ListinoGG__c,Sistema_Origine__c FROM Z_Offerta__c WHERE Id = :recordId LIMIT 1];

            List<Id> listPbs = new List<Id>();
            List<Id> listEstList = new List<Id>();
            Z_Listino__c ListExtGG = new Z_Listino__c();
            Z_Listino__c estListinoFornit = new Z_Listino__c();
            Pricebook2 PbListinoGG = new Pricebook2();
            Pricebook2 pbFornit = new Pricebook2();
            Boolean  isListinoGG = false;
            List<sObject> listsObjs = new List<sObject>();
            Prodotto__c prodCs = Prodotto__c.getInstance();
            //Recupero il listino di riferimento
            for(Z_Listino__c listino: [select Name, Z_Listino__c
                                       from Z_Listino__c
                                       where id = :off.Z_Listino__c]){

                isListinoGG = listino.Name.startsWith(Cost.Listino_GG);
                listPbs.add(listino.Z_Listino__c);
                listEstList.add(off.Z_Listino__c);
            }

            Z_Listino__c estlistinoGG;
            if(off.Z_ListinoGG__c!=null){

                Map<Id, Z_Listino__c> mapEstListGG = Offerta_Utils.RecuperaEstListino(new Set<String>{off.Z_ListinoGG__c});
                system.debug('$$$ mapEstListGG.keySet() '+mapEstListGG.keySet()+' - '+off.Z_ListinoGG__c);
                estlistinoGG = mapEstListGG.get(off.Z_ListinoGG__c);
            }else
                //Si utilizza il listino di default
                //28/01/2016:ABorsani: recupero all'occorrenza il listino estero default
                estlistinoGG = (off.Z_Tipo__c != Cost.RP_SISTEMA_CATALOGO_ESTERO? Offerta.listinoDefGG : Offerta.listinoDefGGEstero);

            if(estlistinoGG!=null && estlistinoGG.id!=null){

                //Si verifica l'esistenza del listino std GG
                List<Pricebook2> listStdGG = [select id
                                                from Pricebook2
                                                where id=:estlistinoGG.Z_Listino__c];
                if(!listStdGG.isEmpty()){

                    listPbs.add(listStdGG[0].Id);
                    listEstList.add(estlistinoGG.id);
                }else{
                    system.debug('Non e\' attivo o non esiste il listino GG. Contattare l\'amministratore di sistema.');
                    //SystemMessage.messageError('Non e\' attivo o non esiste il listino GG. Contattare l\'amministratore di sistema.');
                        return false;
                }
            }else{
                system.debug('Non e\' attivo o non esiste il listino GG. Contattare l\'amministratore di sistema.');
                //SystemMessage.messageError('Non e\' attivo o non esiste il listino GG. Contattare l\'amministratore di sistema.');
                    return false;
            }
            listsObjs.clear();

            //Recupero il listino fornitori per prodotti che iniziano con un determinato
            // prefisso
            Offerta_Utils.RecuperaListinoFornitori(prodCS.Z_ListFornitori__c, listSObjs);
            system.debug('ninjastep listSObjs ' + listSObjs);
            for(sObject sObj: listsObjs)
                if(sObj instanceOf Pricebook2){

                    pbFornit = (Pricebook2)sObj;
                    listPbs.add(pbFornit.Id);
                }else
                    if(sObj instanceOf Z_Listino__c){
                        estListinoFornit = (Z_Listino__c) sObj;
                        listEstList.add(estListinoFornit.Id);
                    }
            listsObjs.clear();
            system.debug('ninjastep isListinoGG ' + isListinoGG);



            Set<id> idProdSet = new set<Id>();
            Map<Id, Decimal> quantityProd = new Map<Id,Decimal>();
            for(Product2 p : productList){
                idProdSet.add(p.Id);
                quantityProd.put(p.Id,p.Z_Quantit_confezione__c);
            }

            List<Product2> productListFinal = new List<Product2>();


            /*List<Product2> selectedArt = new List<Product2>();
            for(Product2 prod: productList)
                if(prod.Z_Selezionato__c)
                    selectedArt.add(prod);
            */
            //List<Product2> listComplProd = new List<Product2>();

            system.debug('$$$ idProdSet '+idProdSet);
            system.debug('$$$ listEstList '+listEstList);
            for(List<Product2> listProd: [Select Id,Z_Costo_produzione__c, ProductCode,Z_NON_BT_LG__c,
                                                // 16/11/2015 -RB: Aggiunti campi Costo PDB e Costo PDB Group
                                                Z_CostoPDB__c, Z_Costo_PDB_Group__c,
                                                // - end
                                                (Select UnitPrice,Pricebook2.Name,Pricebook2Id From PricebookEntries
                                                 Where Pricebook2Id in :listPbs and isActive=true),
                                                (Select Z_PrezzoVariabile__c,Z_Listino__r.Name From Estensioni_prezzi_prodotti__r
                                                 where Z_Listino__c in :listEstList)
                                          From Product2
                                          Where Id IN :idProdSet and isActive = true
                                          order by ProductCode])
                productListFinal.addAll(listProd);

                system.debug('$$$ productListFinal '+productListFinal);

                List<Z_RigaOfferta__c> newRighe = new List<Z_RigaOfferta__c>();

                integer pos = 1;

                for(Product2 prod: productListFinal){

                    system.debug('### prod: '+prod);
                    Z_RigaOfferta__c ro     = new Z_RigaOfferta__c();
                    ro.Z_Offerta__c         = recordId;
                    ro.Z_Prodotto__c        = prod.Id;
                    ro.Z_GruppOfferta__c    = selectedGroup.Id;
                    ro.Z_Costo__c           = prod.Z_Costo_produzione__c;
                    ro.Z_Quantity__c = quantityProd.get(prod.Id);

                    // 16/10/2015 -RB: Valorizzazione Costo PDB e Costo PDB Group
                    ro.Z_Costo_PDB__c = prod.Z_CostoPDB__c;
                    ro.Z_Costo_PDB_Group__c = prod.Z_Costo_PDB_Group__c;
                    // end

                    system.debug('$$$ prod.PriceBookEntries '+prod.PriceBookEntries);
                    if(!prod.PriceBookEntries.isEmpty()){

                        //if(!prod.ProductCode.startsWith(prodCS.Z_CodProdFornitori__c)){   //Prodotto NON associato al listino fornitori
                        if(!prod.Z_NON_BT_LG__c){

                            system.debug('$$$ isListinoGG '+isListinoGG);
                            if(!isListinoGG){   //Il listino sull'offerta NON e' GG

                                for(PriceBookEntry pbe:prod.PriceBookEntries){

                                    system.debug('$$$ pbe.Pricebook2.Name '+pbe.Pricebook2.Name);

                                    if(!pbe.Pricebook2.Name.startsWith(Cost.LISTINO_GG) && (pbFornit==null || (pbFornit!=null && pbe.Pricebook2Id!=pbFornit.Id)))
                                        ro.Z_PrezzoListinoFisso__c = pbe.UnitPrice;
                                    else
                                        if(pbe.Pricebook2.Name.startsWith(Cost.LISTINO_GG)){ro.Z_ListinoGG_Fisso__c = pbe.UnitPrice;        //Prezzo del listino GG
                                        }
                                }
                            }else{
                                    //Il listino sull'offerta e' GG
                                for(PriceBookEntry pbe:prod.PriceBookEntries)
                                    if(pbe.Pricebook2Id!=pbFornit.Id){
                                        ro.Z_PrezzoListinoFisso__c = pbe.UnitPrice;
                                        ro.Z_ListinoGG_Fisso__c = pbe.UnitPrice;    //Prezzo del listino GG
                                    }
                            } //else if(!isListinoGG)

                        }else{

                            //Prodotto associato al listino fornitori
                            for(PriceBookEntry pbe:prod.PriceBookEntries)
                                if(pbe.Pricebook2Id==pbFornit.Id)
                                    ro.Z_PrezzoListinoFisso__c = pbe.UnitPrice; //Prezzo del listino fornitori
                                else
                                    if(pbe.Pricebook2.Name.startsWith(Cost.LISTINO_GG))
                                        ro.Z_ListinoGG_Fisso__c = pbe.UnitPrice;    //Prezzo del listino GG

                        }


                    }

                    //20/11/2012:ABorsani: controllo esistenza prezzo listino
                    if(ro.Z_PrezzoListinoFisso__c==null)
                        ro.Z_NoPrezzoListino__c = true;

                    //12/02/2013:ABorsani: controllo esistenza prezzo listino GG
                    //if(!off.Z_Richiesta_Preventivo__r.Z_VenditaDiretta__c && ro.Z_ListinoGG_Fisso__c==null)   /*Dario Buitta 2023-09-08 Pulizia
                    if(ro.Z_ListinoGG_Fisso__c==null)
                        ro.Z_NoPrezzoListinoGG__c = true;

                    if(!prod.Estensioni_prezzi_prodotti__r.isEmpty()){


                        if(!prod.Z_NON_BT_LG__c){

                            if(!isListinoGG){   //Il listino sull'offerta NON e' GG

                                for(Z_PriceBookEntry__c pbeEx:prod.Estensioni_prezzi_prodotti__r)
                                    if(!pbeEx.Z_Listino__r.Name.startsWith(Cost.LISTINO_GG) && (estListinoFornit==null || ( estListinoFornit!=null  && pbeEx.Z_listino__c!=estListinoFornit.Id)))
                                        ro.Z_PrezzoUnitarioVariabile__c = pbeEx.Z_PrezzoVariabile__c;
                                    else
                                        if(pbeEx.Z_Listino__r.Name.startsWith(Cost.LISTINO_GG))
                                            ro.Z_ListinoGG_Var__c = pbeEx.Z_PrezzoVariabile__c;
                            }else

                                //Il listino sull'offerta e' GG
                                for(Z_PriceBookEntry__c pbeEx:prod.Estensioni_prezzi_prodotti__r)
                                    if(pbeEx.Z_Listino__c!=estListinoFornit.Id){
                                        ro.Z_PrezzoUnitarioVariabile__c = pbeEx.Z_PrezzoVariabile__c;
                                        ro.Z_ListinoGG_Var__c = pbeEx.Z_PrezzoVariabile__c;
                                    }
                        }else{

                            //Prodotto associato al listino fornitori
                            for(Z_PriceBookEntry__c pbeEx:prod.Estensioni_prezzi_prodotti__r)
                                if(pbeEx.Z_Listino__c==estListinoFornit.Id)
                                    ro.Z_PrezzoUnitarioVariabile__c = pbeEx.Z_PrezzoVariabile__c;   //Prezzo del listino fornitori
                                else
                                    if(pbeEx.Z_Listino__r.Name.startsWith(Cost.LISTINO_GG))
                                        ro.Z_ListinoGG_Var__c = pbeEx.Z_PrezzoVariabile__c;         //Prezzo del listino GG

                        }

                    }

                    system.debug('### ro: '+ro);
                    newRighe.add(ro);

                }

            insert(newRighe);
            if(String.isBlank(off.Sistema_Origine__c)){
                List<Sistema_Origine_Labels__mdt> solList= [SELECT OrigineGeneraRighe__c FROM Sistema_Origine_Labels__mdt WHERE DeveloperName = 'OriginiValues'];
                off.Sistema_Origine__c = solList[0].OrigineGeneraRighe__c;
                update off;
            }


            return true;
        }catch(Exception e){return false;
        }

    }
  }