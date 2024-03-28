/**
*	Autore:			Andrea Borsani
*	Data creazione: 29/10/2012
*	Descrizione:	contiene i metodi che recuperano gli sconti da applicare per Righe MDN e Articoli MO
*
*	Change Request:	New "WS_Sconti" --> "WS_Sconti_New"	(Response with three new fields: sc1,sc2,sc3)
**/
public class WS_ScontiManager {
    //public static List<WS_Sconti.outputScontiGGBic> WSResp;	//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
    public static List<WS_Sconti_New.outputScontiGGBic> WSResp;

    //Recupera gli sconti da applicare alle righe MDN
    //public static void retrieveScontiMDN(List<Z_Righe_MDN__c> newRighe, Opportunity opp)
    public static void retrieveScontiMDN(List<Z_Righe_MDN__c> newRighe, Trattativa__c opp) {
        //Roberto BICSWT294 List<Opportunity> listOpty;
        List<Trattativa__c> listOpty;
        if (!VariabiliStatiche.runClonazione && !VariabiliStatiche.runCreaOptyDaRichPrev &&
                !VariabiliStatiche.runValorizzaCampiRigheMDN && !VariabiliStatiche.runErogaExtraTratt)
            // Roberto BICSWT294
            /*listOpty = [Select AccountId, Account.Z_IDCliente__c,
                            Z_GGRiferimento__c, Z_GGRiferimento__r.Z_IDCliente__c,
                            Z_Famiglia_Articolo__c,  Z_Canale__c, Z_Tipo_Negoziazione__c
                      //From Opportunity
                      Where Id=:opp.Id];*/
            listOpty = [
                    Select Cliente__c, Cliente__r.Z_IDCliente__c,
                            GG_Punto_Vendita__c, GG_Punto_Vendita__r.Z_IDCliente__c,
                            Famiglia_Articolo__c, Canale__c, Tipo_Trattativa__c
                    From Trattativa__c
                    Where Id = :opp.Id
            ]; else
                // BICSWT294 listOpty = new List<Opportunity>{opp};
                listOpty = new List<Trattativa__c>{
                        opp
                };

        if (!listOpty.isEmpty()) {
            // Roberto BICSWT294 Opportunity trattativa= listOpty[0];
            Trattativa__c trattativa = listOpty[0];
            system.debug('$$$ trattativa ' + trattativa);
            //Trattativa per Famiglia o Preventivo
            // Roberto BICSWT294	if((trattativa.Z_Famiglia_Articolo__c==Cost.FAMIGLIA || trattativa.Z_Famiglia_Articolo__c==Cost.PREVENTIVO))

            WS_Sconti_New.inputScontiGGBic[] listScontiWS;
            Boolean success = true;
            String errorMsg = '';
            String sourceElement = '';


            if ((trattativa.Famiglia_Articolo__c == Cost.FAMIGLIA || trattativa.Famiglia_Articolo__c == Cost.PREVENTIVO)) {
                //Lista che contiene gli id di tutti i prodotti coinvolti nel trigger
                List<Id> idProdotti = new List<Id>();
                for (Z_Righe_MDN__c riga : newRighe)
                    idProdotti.add(riga.Z_Prodotto__c);

                //Prodotti delle righe MDN
                List<Product2> listaCodiceProd = new List<Product2>();
                Map<Id, String> mapCodiceProd = new Map<Id, String>();

                for (Product2 prod : [Select Id,ProductCode from Product2 where Id IN:idProdotti]) {
                    listaCodiceProd.add(prod);
                    mapCodiceProd.put(prod.Id, prod.ProductCode);
                }

                //istanzio la classe del WS
                //WS_Sconti.ClientiPort  sc = new WS_Sconti.ClientiPort();	//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
                WS_Sconti_New.ClientiPort sc = new WS_Sconti_New.ClientiPort();
                //creo la lista degli input, cioè le informazioni che servono al ws per darmi una risposta
                //WS_Sconti.inputScontiGGBic[] listScontiWS;				//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
                //WS_Sconti_New.inputScontiGGBic[] listScontiWS;  sulla quality non è presente la riga


                String codiceClienteSede;
                integer codiceCliente, codiceSede;
                String[] arrayClienteSede;

                //faccio una distinzione tra SellIn e SellOut  poichè nel sellOut non prendo come codCliente
                //l'Id del cliente. ma l'id del grossista
                // Roberto BICSWT294 if(trattativa.Z_Canale__c==Cost.CANALE_SELLOUT)
                if (trattativa.Canale__c == Cost.CANALE_SELLOUT) {
                    //listScontiWS =  new WS_Sconti.inputScontiGGBic[newRighe.size()];	//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
                    listScontiWS = new WS_Sconti_New.inputScontiGGBic[newRighe.size()];

                    integer i = 0;
                    /* boolean isTrattativa10 = (trattativa.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_10);
                    codiceClienteSede = !isTrattativa10?trattativa.Z_GGRiferimento__r.Z_IDCliente__c:
                                        //Per la trattativa 10 se il cliente è un GG, il campo GG riferimento non sarà valorizzato
                                        //Ad oggi la trattativa 10 è solo per articolo ma per uniformità, il ws degli sconti viene gestito anche nel caso per famiglia
                                        (trattativa.Z_GGRiferimento__c!=null? trattativa.Z_GGRiferimento__r.Z_IDCliente__c: trattativa.Account.Z_IDCliente__c);*/

                    //22/07/2016 Lcoccia: Generalizzata la valorizzazione del cliente: Se è presente il GG di riferimetno si prende questo altrimenti si prende l'Account
                    // BICSWT 294 codiceClienteSede = (trattativa.Z_GGRiferimento__c!=null? trattativa.Z_GGRiferimento__r.Z_IDCliente__c: trattativa.Account.Z_IDCliente__c);
                    codiceClienteSede = (trattativa.GG_Punto_Vendita__c != null ? trattativa.GG_Punto_Vendita__r.Z_IDCliente__c : trattativa.Cliente__r.Z_IDCliente__c);

                    if (codiceClienteSede != null) {
                        arrayClienteSede = codiceClienteSede.split('-');
                        codiceCliente = Integer.valueOf(arrayClienteSede[0]);
                        codiceSede = Integer.valueOf(arrayClienteSede[1]);
                    } else {
                        //12/04/2016:ABorsani: aggiunto per bloccare la chiamata
                        codiceCliente = 0;
                        codiceSede = 0;
                    }

                    system.debug('$$$ trattativa.Z_GGRiferimento__r.Z_IDCliente__c ' + codiceClienteSede);

                    for (Z_Righe_MDN__c r : newRighe) {
                        //WS_Sconti.inputScontiGGBic sconto = new WS_Sconti.inputScontiGGBic();	//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
                        WS_Sconti_New.inputScontiGGBic sconto = new WS_Sconti_New.inputScontiGGBic();

                        sconto.codiceCliente = codiceClienteSede != null ? codiceCliente : 0;
                        sconto.codiceSede = codiceClienteSede != null ? codiceSede : 0;
                        sconto.codiceStruttura = mapCodiceProd.get(r.Z_Prodotto__c); //r.Z_Prodotto__r.ProductCode;
                        listScontiWS[i] = sconto;
                        //IdProd_CodProd.put(r.Z_Prodotto__c,r.Z_Prodotto__r.ProductCode);
                        i++;
                    }
                }

                //BICSWT294 else if(trattativa.Z_Canale__c==Cost.CANALE_SELLIN)
                else if (trattativa.Canale__c == Cost.CANALE_SELLIN) {
                    //listScontiWS = new WS_Sconti.inputScontiGGBic[listaCodiceProd.size()];		//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
                    listScontiWS = new WS_Sconti_New.inputScontiGGBic[listaCodiceProd.size()];

                    integer i = 0;

                    //BICSWT294 codiceClienteSede = trattativa.Account.Z_IDCliente__c;
                    codiceClienteSede = trattativa.Cliente__r.Z_IDCliente__c;

                    if (codiceClienteSede != null) {
                        arrayClienteSede = codiceClienteSede.split('-');
                        codiceCliente = Integer.valueOf(arrayClienteSede[0]);
                        codiceSede = Integer.valueOf(arrayClienteSede[1]);
                    } else {
                        //12/04/2016:ABorsani: aggiunto per bloccare la chiamata
                        codiceCliente = 0;
                        codiceSede = 0;
                    }

                    system.debug('$$$ codiceClienteSede ' + codiceClienteSede);

                    for (Product2 p : listaCodiceProd) {
                        //WS_Sconti.inputScontiGGBic sconto = new WS_Sconti.inputScontiGGBic();	//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3

                        WS_Sconti_New.inputScontiGGBic sconto = new WS_Sconti_New.inputScontiGGBic();

                        sconto.codiceCliente = codiceClienteSede != null ? codiceCliente : 0;
                        sconto.codiceSede = codiceClienteSede != null ? codiceSede : 0;
                        sconto.codiceStruttura = p.ProductCode;
                        listScontiWS[i] = sconto;
                        //IdProd_CodProd.put(p.Id,p.ProductCode);
                        i++;
                    }
                }

                //	INVOCAZIONE WS SCONTI
                //
                if (!Variabilistatiche.uncallWs)
                    WSResp = sc.getScontiGGBic(listScontiWS);

                //creo una mappa in cui per ogni prodotto c'è lo sconto applicato
                boolean setScontoNull = false;

                Map<String, Decimal> scontMap = new Map<String, Decimal>();
                if (WSResp != null)
                    //for(WS_Sconti.outputScontiGGBic curr: WSResp)		//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
                    for (WS_Sconti_New.outputScontiGGBic curr : WSResp) {
                        if (curr.codiceCliente != 0) {
                            scontMap.put(curr.codiceStruttura, curr.sconto);
                            scontMap.put(curr.codiceStruttura + '-1', curr.sc1);//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
                            scontMap.put(curr.codiceStruttura + '-2', curr.sc2);//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
                            scontMap.put(curr.codiceStruttura + '-3', curr.sc3);//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
                        } else {
                            //09/01/2013:ABorsani: qualora non ci fossero dati su eSic, viene resituito
                            // uno sconto negativo, pertanto sulle righe si forzerà il valore a null
                            // BICSWT294 if(curr.codiceCliente==0 && curr.codiceSede==0 && curr.sconto<0 && (trattativa.Z_Tipo_Negoziazione__c=='12' && (curr.sc1 == null || curr.sc2 == null || curr.sc3 == null)))
                            if (curr.codiceCliente == 0 && curr.codiceSede == 0 && curr.sconto < 0 && (trattativa.Tipo_Trattativa__c == '12' && (curr.sc1 == null || curr.sc2 == null || curr.sc3 == null))) {
                                setScontoNull = true;
                                break;
                            }
                        }
                    }

                //ciclo le righe e modifico il valore dello sconto in base alle informazioni ricevute dal Ws
                for (Z_Righe_MDN__c riga : newRighe) {
                    //09/01/2013:ABorsani:qualora su Esic non sono presenti i dati viene restituito un valore negativo,
                    //pertanto forzo lo sconto a null
                    if (!setScontoNull) {
                        //BICSWT294 if (trattativa.Z_Tipo_Negoziazione__c=='12' &&
                        if (trattativa.Tipo_Trattativa__c == '12' &&
                                (scontMap.get(mapCodiceProd.get(riga.Z_Prodotto__c) + '-1') == null ||
                                        scontMap.get(mapCodiceProd.get(riga.Z_Prodotto__c) + '-2') == null ||
                                        scontMap.get(mapCodiceProd.get(riga.Z_Prodotto__c) + '-3') == null)) {
                            riga.Z_PrdDisabilitato__c = true;//01/08/2016 - Rotatori - Inserito Flag se WS restituisce null
                        } else {
                            //riga.Z_Sconto_GG__c = scontMap.get(IdProd_CodProd.get(riga.Z_Prodotto__c))!=null?scontMap.get(IdProd_CodProd.get(riga.Z_Prodotto__c)):0;
                            riga.Z_Sconto_GG__c = scontMap.get(mapCodiceProd.get(riga.Z_Prodotto__c)) != null ? scontMap.get(mapCodiceProd.get(riga.Z_Prodotto__c)) : 0;
                            riga.Z_Sconto1__c = scontMap.get(mapCodiceProd.get(riga.Z_Prodotto__c) + '-1');
                            riga.Z_Sconto2__c = scontMap.get(mapCodiceProd.get(riga.Z_Prodotto__c) + '-2');
                            riga.Z_Sconto3__c = scontMap.get(mapCodiceProd.get(riga.Z_Prodotto__c) + '-3');
                        }
                    } else {
                        riga.Z_Sconto_GG__c = null;
                        riga.Z_PrdDisabilitato__c = true;//01/08/2016 - Rotatori - Inserito Flag se WS restituisce null
                    }
                }
            }
            //BICSWT294 else if(trattativa.Z_Famiglia_Articolo__c==Cost.ARTICOLO)
            else if (trattativa.Famiglia_Articolo__c == Cost.ARTICOLO) {
                ////Recupero il sottogruppo per l'articolo selezionato
                //Map<Id, String> idProdotti = new Map<Id, String>();
                //for(Z_Righe_MDN__c riga: newRighe)
                //    if(!idProdotti.containsKey(riga.Z_Sottogruppo__c))
                //        idProdotti.put(riga.Z_Sottogruppo__c,riga.Z_Sottogruppo__r.ProductCode);
                //

                Set<Id> setSottoGrp = new Set<Id>();
                for (Z_Righe_MDN__c riga : newRighe)
                    if (!setSottoGrp.contains(riga.Z_Sottogruppo__c))
                        setSottoGrp.add(riga.Z_Sottogruppo__c);

                Map<Id, String> mapSottoGrp = new Map<Id, String>();
                for (Product2 prod : [
                        Select Id,ProductCode
                        from Product2
                        where Id IN :setSottoGrp
                ])
                    mapSottoGrp.put(prod.Id, Prod.productCode);


                //List<Product2> listaCodiceProd = [Select Id,ProductCode from Product2 where Id IN :setSottoGrp];
                //Map<Id,String>  IdProd_CodProd = new Map<Id,String>();

                //istanzio la classe del WS
                //WS_Sconti.ClientiPort  sc = new WS_Sconti.ClientiPort ();	//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
                WS_Sconti_New.ClientiPort sc = new WS_Sconti_New.ClientiPort ();
                //WS_Sconti.inputScontiGGBic[] listScontiWS;					//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
                //WS_Sconti_New.inputScontiGGBic[] listScontiWS;

                system.debug('$$$  newRighe.size:  ' + newRighe.size());
                //system.debug('$$$  listaCodiceProd.size:  '+listaCodiceProd.size());

                String codiceClienteSede;
                integer codiceCliente, codiceSede;
                String[] arrayClienteSede;

                //BICSWT294 if(trattativa.Z_Canale__c==Cost.CANALE_SELLOUT)
                if (trattativa.Canale__c == Cost.CANALE_SELLOUT) {
                    //listScontiWS = new WS_Sconti.inputScontiGGBic[newRighe.size()];	//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
                    listScontiWS = new WS_Sconti_New.inputScontiGGBic[newRighe.size()];

                    integer i = 0;

                    System.debug('*** Rotatori codiceClienteSede Cost.CANALE_SELLOUT: ' + codiceClienteSede);
                    /* boolean isTrattativa10 = (trattativa.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_10);
                    codiceClienteSede = !isTrattativa10?trattativa.Z_GGRiferimento__r.Z_IDCliente__c:
                                        //Per la trattativa 10 se il cliente è un GG, il campo GG riferimento non sarà valorizzato
                                        //Ad oggi la trattativa 10 è solo per articolo ma per uniformità, il ws degli sconti viene gestito anche nel caso per famiglia
                                        (trattativa.Z_GGRiferimento__c!=null? trattativa.Z_GGRiferimento__r.Z_IDCliente__c: trattativa.Account.Z_IDCliente__c);*/

                    //22/07/2016 Lcoccia: Generalizzata la valorizzazione del cliente: Se è presente il GG di riferimetno si prende questo altrimenti si prende l'Account
                    //BICSWT294 codiceClienteSede = (trattativa.Z_GGRiferimento__c!=null? trattativa.Z_GGRiferimento__r.Z_IDCliente__c: trattativa.Account.Z_IDCliente__c);
                    codiceClienteSede = (trattativa.GG_Punto_Vendita__c != null ? trattativa.GG_Punto_Vendita__r.Z_IDCliente__c : trattativa.Cliente__r.Z_IDCliente__c);


                    if (codiceClienteSede != null) {
                        arrayClienteSede = codiceClienteSede.split('-');
                        codiceCliente = Integer.valueOf(arrayClienteSede[0]);
                        codiceSede = Integer.valueOf(arrayClienteSede[1]);
                    } else {
                        //12/04/2016:ABorsani: aggiunto per bloccare la chiamata
                        codiceCliente = 0;
                        codiceSede = 0;
                    }

                    for (Z_Righe_MDN__c r : newRighe) {
                        //WS_Sconti.inputScontiGGBic sconto = new WS_Sconti.inputScontiGGBic();	//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
                        WS_Sconti_New.inputScontiGGBic sconto = new WS_Sconti_New.inputScontiGGBic();

                        sconto.codiceCliente = codiceClienteSede != null ? codiceCliente : 0;
                        sconto.codiceSede = codiceClienteSede != null ? codiceSede : 0;
                        sconto.codiceStruttura = mapSottoGrp.get(r.Z_Sottogruppo__c);//r.Z_Sottogruppo__r.ProductCode;

                        listScontiWS[i] = sconto;
                        //IdProd_CodProd.put(r.Z_Sottogruppo__c,r.Z_Sottogruppo__r.ProductCode);
                        i++;
                    }
                }
                //BICSWT294 else if(trattativa.Z_Canale__c==Cost.CANALE_SELLIN)
                else if (trattativa.Canale__c == Cost.CANALE_SELLIN) {
                    //listScontiWS =  new WS_Sconti.inputScontiGGBic[listaCodiceProd.size()];		//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
                    listScontiWS = new WS_Sconti_New.inputScontiGGBic[mapSottoGrp.values().size()];
                    integer i = 0;

                    //codiceClienteSede = trattativa.Account.Z_IDCliente__c;
                    codiceClienteSede = trattativa.Cliente__r.Z_IDCliente__c;
                    if (codiceClienteSede != null) {
                        arrayClienteSede = codiceClienteSede.split('-');
                        codiceCliente = Integer.valueOf(arrayClienteSede[0]);
                        codiceSede = Integer.valueOf(arrayClienteSede[1]);
                    } else {
                        //12/04/2016:ABorsani: aggiunto per bloccare la chiamata
                        codiceCliente = 0;
                        codiceSede = 0;
                    }

                    //for(Product2 p: listaCodiceProd){
                    for (String prodCode : mapSottoGrp.values()) {
                        //WS_Sconti.inputScontiGGBic sconto = new WS_Sconti.inputScontiGGBic();	//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
                        WS_Sconti_New.inputScontiGGBic sconto = new WS_Sconti_New.inputScontiGGBic();

                        sconto.codiceCliente = codiceClienteSede != null ? codiceCliente : 0;
                        sconto.codiceSede = codiceClienteSede != null ? codiceSede : 0;
                        sconto.codiceStruttura = prodCode;//p.Z_Sottogruppo__r.ProductCode;
                        listScontiWS[i] = sconto;
                        //IdProd_CodProd.put(p.Id,p.ProductCode);	//listaCodiceProd contiene i sottogruppi
                        i++;
                    }
                }

                /*
                //12/04/2016:ABorsani: la chiamata NON viene effettuata quando il codice cliente sede non è valorizzato
                if((codiceCliente==null || codiceCliente==0) || (codiceSede==null || codiceSede==0)){

                    for(Z_Righe_MDN__c riga: newRighe)
                        //Imposto lo sconto a null di proposito per prevenire errori
                        riga.Z_Sconto_GG__c = null;

                }else{
                  */
                //
                //	INVOCAZIONE WS SCONTI
                //
                if (!Variabilistatiche.uncallWs)
                    WSResp = sc.getScontiGGBic(listScontiWS);

                boolean setScontoNull = false;

                Map<String, Decimal> scontMap = new Map<String, Decimal>();
                if (WSResp != null)
                    //for(WS_Sconti.outputScontiGGBic curr: WSResp)		//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
                    for (WS_Sconti_New.outputScontiGGBic curr : WSResp) {
                        if (curr.codiceCliente != 0) {
                            System.debug('*** Rotatori - curr.sconto: ' + curr.sconto);
                            scontMap.put(curr.codiceStruttura, curr.sconto);
                            scontMap.put(curr.codiceStruttura + '-1', curr.sc1);//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
                            scontMap.put(curr.codiceStruttura + '-2', curr.sc2);//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
                            scontMap.put(curr.codiceStruttura + '-3', curr.sc3);//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
                        } else {
                            //09/01/2013:Ablorsani: qualora non ci fossero dati su eSic, viene resituito
                            // uno sconto negativo, pertanto sulle righe si forzerà il valore a null
                            //BICSWT294 if(curr.codiceCliente==0 && curr.codiceSede==0 && curr.sconto<0 && (trattativa.Z_Tipo_Negoziazione__c=='12' && (curr.sc1 == null || curr.sc2 == null || curr.sc3 == null)))
                            if (curr.codiceCliente == 0 && curr.codiceSede == 0 && curr.sconto < 0 && (trattativa.Tipo_Trattativa__c == '12' && (curr.sc1 == null || curr.sc2 == null || curr.sc3 == null))) {
                                setScontoNull = true;
                                break;
                            }
                        }
                    }

                system.debug('$$$ setScontoNull ' + setScontoNull);

                for (Z_Righe_MDN__c riga : newRighe) {

                    //09/01/2013:ABorsani:qualora su Esic non sono presenti i dati viene restituito un valore negativo,
                    //pertanto forzo lo sconto a null
                    if (!setScontoNull) {
                        //BICSWT294 if (trattativa.Z_Tipo_Negoziazione__c=='12' &&
                        if (trattativa.Tipo_Trattativa__c == '12' &&
                                (scontMap.get(mapSottoGrp.get(riga.Z_Sottogruppo__c) + '-1') == null ||
                                        scontMap.get(mapSottoGrp.get(riga.Z_Sottogruppo__c) + '-2') == null ||
                                        scontMap.get(mapSottoGrp.get(riga.Z_Sottogruppo__c) + '-3') == null)) {
                            riga.Z_PrdDisabilitato__c = true;//04/08/2016 - Rotatori - Inserito Flag se WS restituisce null
                        } else {
                            //riga.Z_Sconto_GG__c =scontMap.get(IdProd_CodProd.get(riga.Z_Sottogruppo__c))!=null?scontMap.get(IdProd_CodProd.get(riga.Z_Sottogruppo__c)):0;
                            riga.Z_Sconto_GG__c = scontMap.get(mapSottoGrp.get(riga.Z_Sottogruppo__c)) != null ? scontMap.get(mapSottoGrp.get(riga.Z_Sottogruppo__c)) : 0;
                            riga.Z_Sconto1__c = scontMap.get(mapSottoGrp.get(riga.Z_Sottogruppo__c) + '-1');
                            riga.Z_Sconto2__c = scontMap.get(mapSottoGrp.get(riga.Z_Sottogruppo__c) + '-2');
                            riga.Z_Sconto3__c = scontMap.get(mapSottoGrp.get(riga.Z_Sottogruppo__c) + '-3');
                        }
                    } else {
                        riga.Z_Sconto_GG__c = null;
                        riga.Z_PrdDisabilitato__c = true;    //27/07/2016 - Rotatori - Trattativa VD Casella di Controllo Prodotto Disabilitato
                    }
                }
                //}
            } else
                    throw new MyException('Canale della trattativa e/o livello gerarchico prodotti non definito correttamente. Verificare e riprovare.');
            //System.assert(false,'Canale della trattativa e/o livello gerarchico prodotti non definito correttamente. Verificare e riprovare.');


            CustomLog.logDBresult(success, 'WS_ScontiManager.retrieveScontiMDN', 'WS_Sconti_New', errorMsg, JSON.serialize(listScontiWS), JSON.serialize(WSResp), sourceElement);
            VariabiliStatiche.runRecScontistica = true;
            //if(isOpty)
            //	 VariabiliStatiche.runCopiaGGRif = true;
        }
    }

    //Restituisce gli sconti relativi agli articoli MO aggiunti dall'omonimo elenco correlato sulle opportunità
    public static void retrieveScontiArticoliMO(List<Z_Articoli_MO__c> listArticoli) {

        //Determino le trattative e i prodotti relativi ai record
        Set<Id> setArtMo = new Set<Id>();

        List<Id> listOpty = new List<Id>();
        Set<Id> setOpty = new Set<Id>();

        for (Z_Articoli_MO__c artMo : listArticoli) {

            setArtMo.add(artMo.Z_Prodotto__c);

            if (!setOpty.contains(artMo.Trattativa__c)) {
                listOpty.add(artMo.Trattativa__c);
                setOpty.add(artMo.Trattativa__c);
            }
        } //for(Z_Articoli_MO__c artMo: listArticoli)

        //Sulla base dei nuovi prodotti da inserire nella trattativa ricerco i soli attivi (anche se non abilitati all'MDN)
        Map<Id, Product2> infoProdotto = new Map<Id, Product2>();
        for (List<Product2> p : [
                Select Id,Z_Sottogruppo__c, Z_Sottogruppo__r.ProductCode
                From Product2
                Where Id IN (
                        Select Product2Id
                        From PricebookEntry
                        Where (Pricebook2.Name like :Cost.LISTINO_RR + '%' and Pricebook2.IsActive = true) and IsActive = true
                        and Product2.IsActive = true and Product2.Id IN :setArtMo
                )
        ])
            infoProdotto.putAll(p);

        Map<Id, String> idSottogruppo = new Map<Id, String>();
        for (Product2 prod : infoProdotto.values())
            if (!idSottogruppo.containsKey(prod.Z_Sottogruppo__c))
                idSottogruppo.put(prod.Z_Sottogruppo__c, prod.Z_Sottogruppo__r.ProductCode);

        //Recupero le trattative
        // BICSWT294 Map<Id,Opportunity> mapOpp = new Map<Id,Opportunity>([select id,Z_GGRiferimento__r.Z_IdCliente__c
        // BICSWT294 													  from Opportunity
        // BICSWT294 													  where id in :setOpty]);
        Map<Id, Trattativa__c> mapOpp = new Map<Id, Trattativa__c>([
                select id,GG_Punto_Vendita__r.Z_IdCliente__c
                from Trattativa__c
                where id in :setOpty
        ]);


        //28/09/2012:ABorsani: la scontistica viene recuperata da ws
        //WS_Sconti.ClientiPort wsSconti = new WS_Sconti.ClientiPort();		//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
        WS_Sconti_New.ClientiPort wsSconti = new WS_Sconti_New.ClientiPort();

        //Creo la lista degli input, cioè le informazioni che servono al ws per darmi una risposta
        //WS_Sconti.inputScontiGGBic[] listScontiWS =  new WS_Sconti.inputScontiGGBic[listArticoli.size()];	//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
        WS_Sconti_New.inputScontiGGBic[] listScontiWS = new WS_Sconti_New.inputScontiGGBic[listArticoli.size()];
        Map<Id, String> mapIdProd_CodProd = new Map<Id, String>();
        System.debug('listScontiWS ' + listScontiWS.size());
        Boolean success = true;
        String errorMsg = '';
        String sourceElement = '';

        String codiceGG;
        //String	tipoNegoziazione;	//03/08/2016 - Rotatori - Per recuperare il Tipo di trattativa ed applicare la logica del WS sconti più avanti

        try {
            integer i = 0;

            for (Z_Articoli_MO__c artMo : listArticoli) {

                codiceGG = mapOpp.get(artMo.Trattativa__c).GG_Punto_Vendita__r.Z_IdCliente__c;
                //tipoNegoziazione	=	mapOpp.get(artMo.Z_Trattativa__c).Z_Tipo_Negoziazione__c;	//03/08/2016 - Rotatori - Per recuperare il Tipo di trattativa ed applicare la logica del WS sconti più avanti

                system.debug('$$$  codiceGG ' + codiceGG);

                //WS_Sconti.inputScontiGGBic sconto 	= new WS_Sconti.inputScontiGGBic();	//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
                WS_Sconti_New.inputScontiGGBic sconto = new WS_Sconti_New.inputScontiGGBic();
                sconto.codiceCliente = codiceGG != null ? Integer.valueOf(codiceGG.split('-').get(0)) : 0;
                sconto.codiceSede = codiceGG != null ? Integer.valueOf(codiceGG.split('-').get(1)) : 0;
                sconto.codiceStruttura = infoProdotto.get(artMo.Z_Prodotto__c).Z_Sottogruppo__r.ProductCode;
                listScontiWS[i] = sconto;

                mapIdProd_CodProd.put(artMo.Z_Prodotto__c, sconto.codiceStruttura);
                i++;

            }

            if (!Variabilistatiche.uncallWs)
                WSResp = wsSconti.getScontiGGBic(listScontiWS);

            system.debug('$$$ WSResp: ' + WSResp);
            boolean setScontoNull = false;

            Map<String, Decimal> scontMap = new Map<String, Decimal>();
            if (WSResp != null)
                //for(WS_Sconti.outputScontiGGBic curr: WSResp)	//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
                for (WS_Sconti_New.outputScontiGGBic curr : WSResp) {
                    if (curr.codiceCliente != 0) {
                        scontMap.put(curr.codiceStruttura, curr.sconto);
                        scontMap.put(curr.codiceStruttura + '-1', curr.sc1);//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
                        scontMap.put(curr.codiceStruttura + '-2', curr.sc2);//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
                        scontMap.put(curr.codiceStruttura + '-3', curr.sc3);//27/07/2016 - Rotatori - Nuovo WS con Sconti nuovi sc1-sc2-sc3
                    } else {
                        //09/01/2013:Ablorsani: qualora non ci fossero dati su eSic, viene resituito
                        // uno sconto negativo, pertanto sulle righe si forzerà il valore a null
                        if (curr.codiceCliente == 0 && curr.codiceSede == 0 && curr.sconto < 0) {
                            setScontoNull = true;
                            break;
                        }
                    }
                }

            system.debug('$$$ setScontoNull ' + setScontoNull);

            Z_Articoli_MO__c tmpArtMo;

            for (Z_Articoli_MO__c artMo : listArticoli)
                if (infoProdotto.containsKey(artMo.Z_Prodotto__c)) {
                    //09/01/2013:ABorsani:qualora su Esic non sono presenti i dati viene restituito un valore negativo,
                    //pertanto forzo lo sconto a null
                    if (!setScontoNull)
                        artMo.Z_ScontoGG_App__c = scontMap.get(mapIdProd_CodProd.get(artMo.Z_Prodotto__c)) != null ? scontMap.get(mapIdProd_CodProd.get(artMo.Z_Prodotto__c)) : 0; else
                            artMo.Z_ScontoGG_App__c = null;

                    system.debug('$$$ artMo ' + artMo);
                }
        } catch (Exception e) {
            system.debug('$$$ e ' + e);
            success = false;
            errorMsg = e.getMessage() + '\nStack Trace: ' + e.getStackTraceString();

        }

        CustomLog.logDBresult(success, 'WS_ScontiManager.retrieveScontiArticoliMO', 'WS_Sconti_New', errorMsg, JSON.serialize(listScontiWS), JSON.serialize(WSResp), sourceElement);

    }
}