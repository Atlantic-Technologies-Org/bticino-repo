/**
 *  Author:         -
 *  Created date:   -
 *  Description:    Controller for Visualforce Page BS_OpportunityStampa
 *  Test Class:     TEST_BS_Stampa
 *
 */
public class BS_Stampa {

    public String oppId{get;set;}
    public Opportunity opp{get;set;}
    public Offerta__c offCS{get;set;}
    public String parString{get;set;}
    public String sNegoziazione{get;set;}
    public String sRiepilogo{get;set;}
    public List<BS_Opportunity_StampaPreventivo.PreventiviWr> listPreWr{get;set;}
    public String whoIs {get;set;}
    public String accId{get;set;}
    public Account acc{get;set;}
    public List<Z_Offerta__c> prev2Show{get;set;}
    public List<Z_Gruppo_offerta__c> group2Sort{get;set;}
    public List<Z_Gruppo_offerta__c> group2Show{get;set;}
    public List<Z_rigaOfferta__c> righe2Show{get;set;}
    public List<OpportunityLineItem> listOpportunityLineItem{get;set;}
    public List<negoziazione> listNegoziazione{get; set;}

    public List<custOfferta> listOff{get;set;}
    public Integer totNumQMC{get;set;}
    public String sTotNumQMC{get;set;}

    public Double prezFin{get; set;}
    public String sPrezFin{get; set;}
    public Double listFin{get; set;}
    public String sListFin{get; set;}

    public String StrNumVersione{get;set;}
    public String sDtToday{get {return date.today().format();}}

    public String totIQNeg{get;set;}
    public String totGGNeg{get;set;}

    public Boolean viewNumQuadriPrev{get;set;}
    public Boolean viewNote{get;set;}
    public Boolean isNumberQuadri{get;set;}
    public Boolean isVisualizzaSummary{get;set;}
    public Boolean isVisualizzaNegoziazione{get;set;}
    public Boolean isVisualizzaRiepilogo{get;set;}

    public Boolean isLotti{get;set;}

    //public Boolean viewOnlyCommiss{get;set;}
    public Boolean isCliente{get;set;}

    public String StampaIntro {get;set;} //LaTrap BICSWT-783

    //02/10/2020:ABorsani:added for Modifiche a flusso di preventivazione RTA
    public  String  sTipoCEB    {get; set;}
    public  String  sTipoRTa    {get; set;}
    //

    public BS_Stampa(){//ApexPages.StandardController stdCtrl

        //02/10/2020:ABorsani:added for Modifiche a flusso di preventivazione RTA
        sTipoCEB = Cost.RP_SISTEMA_CEB;
        sTipoRTA = Cost.RP_SISTEMA_RTA;
        //

        offCS = Offerta__c.getInstance();
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();

        oppId = mapParams.get('oppId');
        getOpportunity();

        //parString = mapParams.get('parString');
        parString       = opp.ParametriStampaPrev__c;
        accId           = mapParams.get('selectedAccountId');
        whoIs           = mapParams.get('sWho');
        sNegoziazione   = mapParams.get('sNegoziazione');
        sRiepilogo      = mapParams.get('sRiepilogo');

        System.Debug('VerifyLimits: BS_Stampa before deserialize listPreWr Limits.getHeapSize() ' + Limits.getHeapSize() + ' Limits.getLimitHeapSize() ' + Limits.getLimitHeapSize());
        listPreWr = new List<BS_Opportunity_StampaPreventivo.PreventiviWr>();
        listPreWr = (List<BS_Opportunity_StampaPreventivo.PreventiviWr>)JSON.deserialize(parString,List<BS_Opportunity_StampaPreventivo.PreventiviWr>.class);
        System.Debug('VerifyLimits: BS_Stampa after deserialize listPreWr Limits.getHeapSize() ' + Limits.getHeapSize() + ' Limits.getLimitHeapSize() ' + Limits.getLimitHeapSize());

        prev2Show = new List<Z_Offerta__c>();
        group2Show = new List<Z_Gruppo_offerta__c>();
        group2Sort = new List<Z_Gruppo_offerta__c>();
        listOpportunityLineItem = new List<OpportunityLIneItem>();

        listOff = new List<CustOfferta>();
        listNegoziazione = new List<negoziazione>();
        isCliente = true;
        isVisualizzaSummary = true;

        if(listPreWr.isEmpty()){isVisualizzaSummary = false;}

        viewNumQuadriPrev = false;
        viewNote = false;
        isNumberQuadri = false;
        isVisualizzaRiepilogo = false;

        if(sRiepilogo == 'Y'){
            isVisualizzaRiepilogo = true;
        }

        isVisualizzaNegoziazione = false;
        if(sNegoziazione == 'Y'){
            isVisualizzaNegoziazione = true;
        }

        sPrezFin    =   '';
        prezFin     =   0;
        sListFin    =   '';
        listFin     =   0;

        totNumQMC   =   0;
        sTotNumQMC  =   '';
        totIQNeg    =   '';
        totGGNeg    =   '';

        init();

    }

    public void init(){

        getAccount();
        createCust();
        if(isVisualizzaNegoziazione){getOpportunityLineItem();}

        Integer numVersione = 0;
        if(opp.VersioneStampaPreventivo__c == null){numVersione = 1;}else{numVersione=(Integer)opp.VersioneStampaPreventivo__c + 1;}
        StrNumVersione = ''+numVersione;
        if(opp.TotaleCostoAcquistoGG__c!=null){totGGNeg=''+(opp.TotaleCostoAcquistoGG__c).setScale(4);}
        if(opp.TotaleIQ__c!=null){totIQNeg=''+(opp.TotaleIQ__c).setScale(4);}



        //    Cost.pageRefContent = ApexPages.currentPage().getContent();

        //LaTrap BICSWT-783
        List<TestoCustomStampaPdf__mdt> TestoCustomStampaPdfList = [SELECT TestoStampaPreventivo__c FROM TestoCustomStampaPdf__mdt WHERE DeveloperName='BS_StampaIntro'];
        StampaIntro = TestoCustomStampaPdfList.size()>0?TestoCustomStampaPdfList[0].TestoStampaPreventivo__c:'Gentile cliente le inviamo elenco materiale e prezzi come da lei richiesti';
    }

    public void getOpportunity(){
        opp = [
                SELECT Id,Name,Codice_Opportunita__c,AccountId,OwnerId,Owner.Name,Description,Cantiere_via__c,Cantiere_CAP__c,
                        Cantiere_citta__c,Cantiere_provincia__c,Cantiere_Nazione__c,OggettoOfferta__c,VersioneStampaPreventivo__c,
                        TotaleCostoAcquistoGG__c,TotaleIQ__c,ParametriStampaPrev__c
                FROM Opportunity WHERE Id =: oppId
        ];
    }
    public void getOpportunityLineItem(){
        listOpportunityLineItem = [SELECT Id,Product2.ProductCode,Product2.Name,Quantity,TotaleCostoAcquistoGG__c,NettoIQ__c,ScontoFinale__c
        FROM OpportunityLineItem WHERE OpportunityId=:oppId ORDER BY Product2.ProductCode ASC];
        for(OpportunityLineItem myLine :listOpportunityLineItem){
            negoziazione recordNeg = new negoziazione();
            recordNeg.idOpportunity = oppId;
            recordNeg.idOppLineItem = myLine.Id;
            recordNeg.nomeProdotto = myLine.Product2.Name;
            recordNeg.codiceProdotto = myLine.Product2.ProductCode;

            recordNeg.sconto = '';
            recordNeg.nettoIQ = '';
            recordNeg.quantita = '';
            recordNeg.acquistoGG = '';
            Decimal val = 0;
            Decimal arrVal = 0;
            if(myLine.ScontoFinale__c!=null){
                val = myLine.ScontoFinale__c;
                //arrVal = val.setScale(2);
                recordNeg.sconto = ''+val;
            }
            if(myLine.Quantity!=null){
                val = myLine.Quantity;
                //arrVal = val.setScale(2);
                recordNeg.quantita = ''+val;
            }
            if(myLine.NettoIQ__c!=null){
                val = myLine.NettoIQ__c;
                arrVal = val.setScale(4);
                recordNeg.nettoIQ = ''+arrVal;
            }
            if(myLine.TotaleCostoAcquistoGG__c!=null){
                val = myLine.TotaleCostoAcquistoGG__c;
                arrVal = val.setScale(4);
                recordNeg.acquistoGG = ''+arrVal;
            }
            listNegoziazione.add(recordNeg);
            /* myLine.ScontoFinale__c; */
        }
    }
    public void getAccount(){
        String IdAccount = '';
        system.debug('getAccount accId ' + accId + ' ' + string.isNotBlank(accId) + ' whoIs ' + whoIs);
        IdAccount = opp.AccountId;
        isCliente = whoIs!='G'?true:false;

        if(string.isNotBlank(accId) && accId !=opp.AccountId ){
            IdAccount = accId;
            //isCliente=false;
            /*if(accId !=opp.AccountId){
                isCliente=false;
            } else {
                isCliente=true;
            }*/
        }
        acc = [SELECT Id,Name,BillingStreet,BillingPostalCode,BillingCity,BillingState,BillingCountry,Z_Partita_IVA__c FROM Account WHERE Id =:IdAccount];

    }

    public void createCust(){
        List<String> listIdPrev = new List<String>();
        List<String> listIdGruppo = new List<String>();
        for(BS_Opportunity_StampaPreventivo.PreventiviWr myWr :  listPreWr){
            listIdPrev.add(myWr.idPreventivo);
        }
        System.Debug('VerifyLimits: createCust before listIdPrev Limits.getHeapSize() ' + Limits.getHeapSize() + ' Limits.getLimitHeapSize() ' + Limits.getLimitHeapSize());

        if(!listIdPrev.isEmpty()){
            prev2Show = [SELECT Id,Name,Z_Normativa__c,Z_Variante_Quadri__c,Z_Num_QMC__c,Z_TipoImballo__c,Z_Trasporto__c,Z_Listino__r.Name4Stampa__c,Z_Listino__r.Name,
                    Z_CostoTrasporto__c,Z_CostoImballo__c,Z_NoteCliente__c,VersionePreventivo__c
            FROM Z_Offerta__c WHERE Id IN: listIdPrev];

            group2Show = [SELECT Id,Name,Z_offerta__c,Z_QuadroMontatoCablato__c,Z_TotQuadri_NettoIQ__c,Z_TotaleFTC__c,Z_TotQMC_TotaleListino__c,
                    Z_TotQMC_PrezzoTrasfIQ__c,Z_TotQMC_PrezzoTrasform__c,Z_Offerta__r.Z_Stato__c,Z_Sconto__c,Z_ScontoTotale__c,Z_Descrizione__c,
                    Z_CostoMontaggio__c,Z_Totale_QMC__c,Z_TotQMC_ListinoGG__c,Z_TotQuadri_NettoGG__c,Z_ScontoGG__c,Z_ScontoTotaleGG__c,
                    Z_Offerta__r.Z_Variante_Quadri__c,Z_Quantita__c,Z_TotQMC_PrezzoVendita__c,Z_TotQMC_PrezzoFTC__c,Z_TotaleListino__c,Z_Note_Validita__c,
                    Z_Descrizione_Articolo_Speciale__c,Z_GestioneLotti__c,Z_TotQMC_GGCommerciale__c,Z_Totale_GG_Commerciale__c,Z_TotaleVendita__c,Note__c,TotalePrezzoNetto__c,TotalePrezzoNettoGG__c,TotaleNoPrezzoNetto__c,TotaleNoPrezzoNettoGG__c,Z_TotaleGG__c,Z_TotNettoIQ__c, OrdineStampa__c, Z_ODL__c //BICSWT-912 - 13/10/2020
            FROM Z_Gruppo_offerta__c
            //WHERE Z_Offerta__c IN: listIdPrev];
            WHERE ((Z_Offerta__c IN: listIdPrev AND GruppoVariato__c=false)
            OR (Z_Offerta__r.Z_RichiestaPrevOrig__c IN: listIdPrev AND Z_Offerta__r.Z_Stato__c='Elaborata')) order by OrdineStampa__c ];
        }
        List<AggregateResult> numeroGruppi = new List<AggregateResult>();
        numeroGruppi = [SELECT Count(Id) numero,Z_offerta__c prev
        FROM Z_Gruppo_offerta__c WHERE Z_offerta__c IN: listIdPrev
        GROUP BY Z_offerta__c HAVING Count(Id)>1];
        Map<String,Integer> mapNumeroGruppi = new Map<String,Integer>();
        for(AggregateResult myAggregate : numeroGruppi){
            mapNumeroGruppi.put((String)myAggregate.get('prev'),(Integer)myAggregate.get('numero'));//();// Integer i = (Integer)myAggregate.get('numero');
        }

        for(Z_Gruppo_offerta__c myGruppo : group2Show){
            listIdGruppo.add(myGruppo.Id);
        }

        System.Debug('VerifyLimits: createCust before listIdGruppo Limits.getHeapSize() ' + Limits.getHeapSize() + ' Limits.getLimitHeapSize() ' + Limits.getLimitHeapSize());

        /*
        for(AggregateResult myAggregate : numeroGruppi){
            listIdPrevGr2Show.add((String)myAggregate.get('prev'));// Integer i = (Integer)myAggregate.get('numero');
        }
        */
        //TODO bDettaglioArticoli
        Boolean showRows = false;
        for(BS_Opportunity_StampaPreventivo.PreventiviWr myWr :  listPreWr){
            System.debug('debug for query ' + myWr.nomePreventivo + ' ' + myWr.bDettaglioArticoli);
            if(myWr.bDettaglioArticoli){

                showRows = true;
                break;
            }
        }

        System.debug('debug for query showRows' +showRows);
        if(showRows && !listIdGruppo.isEmpty()){
            righe2Show = [SELECT Id,Z_GruppOfferta__c,Z_Quantity__c,Z_PrezzoCommerciale__c,Z_ScontoTotale__c,Z_TotalePrezzoCommerciale__c,Z_PrezzoListino__c,
                    Z_PrezzoVendita__c,Z_DescrTradotta__c,Z_Descrizione__c,Z_PrezzoListinoStandard__c,Z_DimA__c,Z_DimB__c,Z_DimC__c,Z_DimU__c,
                    Z_TotaleVendita__c,Z_Margine__c,Z_PrezzoListinoFisso__c,Z_TotaleListino__c,Z_Posizione__c,Z_Costo__c,Z_Prodotto__r.ProductCode,
                    Z_Prodotto__r.Description,Z_Prodotto__r.Name,Z_TotaleListinoNOQMC__c,Z_PrezzoLotto1__c,Z_PrezzoLotto2__c,Z_PrezzoLotto3__c,Z_PrezzoGG__c,
                    Z_QuantityLotto2__c,Z_QuantityLotto3__c,Z_PrezzoGGLotto1__c,Z_PrezzoGGLotto2__c,Z_PrezzoGGLotto3__c,Z_Offerta__r.Z_Stato__c,
                    Z_Prezzo_GG_Commerciale__c,Z_ListinoGG__c,Z_ScontoTotaleGG__c,Z_TotalePrezzoGG__c,Z_Totale_GG_Commerciale__c,Z_TotaleListinoGG__c,
                    Z_NonFornibile__c,Z_QtaMinAcq__c,Z_ScontoCommerciale__c,Prezzo_Netto__c,Prezzo_Netto_IQ__c,Prezzo_Netto_GG__c,Z_ListinoQMC__c
            FROM Z_RigaOfferta__c WHERE Z_GruppOfferta__c IN :listIdGruppo ORDER BY Z_Offerta__c,Z_GruppOfferta__r.Name,Z_Posizione__c];
        }





        System.Debug('VerifyLimits: createCust before countCicle Limits.getHeapSize() ' + Limits.getHeapSize() + ' Limits.getLimitHeapSize() ' + Limits.getLimitHeapSize());
        Integer countCicle = 0;
        for(BS_Opportunity_StampaPreventivo.PreventiviWr myWr :  listPreWr){
            System.Debug('VerifyLimits: createCust countCicle ' + countCicle + ' Limits.getHeapSize() ' + Limits.getHeapSize() + ' Limits.getLimitHeapSize() ' + Limits.getLimitHeapSize());
            custOfferta cust = new custOfferta();
            cust.idPreventivo=myWr.idPreventivo;
            cust.nomePreventivo=myWr.nomePreventivo;
            cust.codicePreventivo = myWr.codicePreventivo; //LaTrap BICSWT-783
            cust.tipoPreventivo=myWr.tipoPreventivo;
            cust.tipoAggregazione=myWr.tipoAggregazione;
            cust.versionePreventivo=myWr.versionePreventivo;

            cust.bWantGestioneLotti=myWr.bWantGestioneLotti;
            cust.bScontoFinale=myWr.bScontoFinale;
            cust.bQuantitaMinima=myWr.bQuantitaMinima;
            cust.bQuantita=myWr.bQuantita;
            cust.bPrezzoFinale=myWr.bPrezzoFinale;
            cust.bNonFruibile=myWr.bNonFruibile;
            cust.bListino=myWr.bListino;
            cust.bTrasformazione=myWr.bTrasformazione;
            cust.bPosizione=myWr.bPosizione;

            cust.bDettaglioArticoli=myWr.bDettaglioArticoli;
            cust.bSommarioQuadri=myWr.bSommarioQuadri;
            cust.bNote=myWr.bNote;

            myWr.bPrezzoNetto = myWr.bPrezzoNetto!=null?myWr.bPrezzoNetto:false ;
            cust.bPrezzoNetto=myWr.bPrezzoNetto;
            cust.bVisualizzaPrezzoElenco=myWr.bVisualizzaPrezzoElenco;
            cust.bVisualizzaArticoli = myWr.bVisualizzaArticoli;

            cust.viewNumQuadri=false;
            cust.isQMC=false;
            cust.isVariante=false;
            cust.hideIntestGruppoDettArt=true;

            cust.costoImb = 0;
            cust.costoTrasp = 0;
            cust.totList = 0;
            cust.totVend = 0;
            cust.totTrasf = 0;
            cust.totalePrezzoNetto = 0;
            cust.totaleNoPrezzoNetto = 0;
            cust.sTotNumQMC = '';

            cust.listGruppoOfferta = new List<gruppoPrev>();
            cust.listTotOff = new List<CustTotOff>();

            List<gruppoPrev> myList = new List<gruppoPrev>();


            cust.normativaQuadri = null;
            cust.nota = null;
            /* INFO SUL PREV */
            for(Z_Offerta__c myPrev : prev2Show){
                cust.off=myPrev;
                cust.nomeListino=String.isNotBlank(myPrev.Z_Listino__r.Name4Stampa__c)?myPrev.Z_Listino__r.Name4Stampa__c:myPrev.Z_Listino__r.Name;
                if(myWr.idPreventivo == myPrev.Id){
                    cust.nota = myPrev.Z_NoteCliente__c;
                    cust.sTrasporto = myPrev.Z_Trasporto__c;
                    cust.sTipoImballo = myPrev.Z_TipoImballo__c;
                    cust.isVariante = myPrev.Z_Variante_Quadri__c;
                    if(myPrev.Z_NoteCliente__c!=null){cust.nota = myPrev.Z_NoteCliente__c;viewNote=true;}
                    if(myPrev.Z_CostoImballo__c!=null){cust.costoImb = myPrev.Z_CostoImballo__c;}
                    if(myPrev.Z_CostoTrasporto__c!=null){cust.costoTrasp = myPrev.Z_CostoTrasporto__c;}
                    if(myWr.tipoPreventivo == 'Quadri'){
                        cust.sTotNumQMC = StringUtilities.formatDecimali(0, (Double)myPrev.Z_Num_QMC__c);
                        isNumberQuadri = true;
                    }

                    if(string.isNotBlank(myPrev.Z_Normativa__c) && myWr.tipoPreventivo == 'Quadri'){
                        cust.normativaQuadri = myPrev.Z_Normativa__c;
                    }
                    if(mapNumeroGruppi.containsKey(myPrev.Id) && cust.bSommarioQuadri){
                        cust.hideIntestGruppoDettArt=false;
                    }
                }
            }
            /* INFO SUI GRUPPI*/
            for(Z_Gruppo_offerta__c myGroup : group2Show){
                if(myWr.idPreventivo == myGroup.Z_offerta__c){
                    gruppoPrev gruppo = new gruppoPrev();
                    gruppo.idGruppo = myGroup.Id;
                    gruppo.idPreventivo = myWr.idPreventivo;
                    gruppo.nomeGruppo = myGroup.Name;
                    if(string.isNotBlank(myGroup.Z_Descrizione__c) && myGroup.Z_Descrizione__c != myGroup.Name) gruppo.nomeGruppo = myGroup.Name + ' - ' + myGroup.Z_Descrizione__c;
                    gruppo.grpOff = myGroup;
                    gruppo.note = myGroup.Note__c;
                    gruppo.descrizioneGruppo = myGroup.Z_Descrizione__c;
                    gruppo.odl = myGroup.Z_ODL__c;          //BICSWT-912 - 13/10/2020
                    gruppo.descrizioneArticolo = myGroup.Z_Descrizione_Articolo_Speciale__c;
                    gruppo.bGestioneLotti = myGroup.Z_GestioneLotti__c;

                    gruppo.sTotalePrezzoGGLav = 0;

                    if(showRows && myWr.bDettaglioArticoli && myWr.tipoPreventivo!='Ceb quadri speciali'){
                        gruppo.listCRO = new List<custRigaOff>();
                        for(Z_RigaOfferta__c myRiga : righe2Show){
                            if(myGroup.Id == myRiga.Z_GruppOfferta__c){
                                custRigaOff riga = new custRigaOff(myRiga,null,offCS);
                                gruppo.listCRO.add(riga);
                            }
                        }
                    }

                    if(showRows){


                        gruppo.atLeast1NPN = false;
                        gruppo.atLeast1PN = false;
                        //system.debug('latrapPrezzoNetto myWr.bPrezzoNetto ' + myWr.bPrezzoNetto);

                        for(Z_RigaOfferta__c myRiga : righe2Show){
                            if(myGroup.Id == myRiga.Z_GruppOfferta__c){
                                if(myRiga.Prezzo_Netto__c){
                                    gruppo.atLeast1PN = true;
                                } else {
                                    gruppo.atLeast1NPN = true;
                                }
                                if(gruppo.atLeast1PN && gruppo.atLeast1NPN){
                                    break;
                                }
                            }
                        }

                        gruppo.sTotPrezziNetti =  StringUtilities.formatDecimali(0, (Double)myGroup.TotalePrezzoNetto__c);
                        gruppo.sTotPrezziNettiGG = StringUtilities.formatDecimali(0, (Double)myGroup.TotalePrezzoNettoGG__c);
                        gruppo.sTotNoPrezziNetti = StringUtilities.formatDecimali(0, (Double)myGroup.TotaleNoPrezzoNetto__c);
                        gruppo.sTotNoPrezziNettiGG = StringUtilities.formatDecimali(0, (Double)myGroup.TotaleNoPrezzoNettoGG__c);



                        Decimal totListinoPN = 0;
                        Decimal totListinoPNGG = 0;
                        for(Z_RigaOfferta__c myRiga : righe2Show){
                            if(myGroup.Id == myRiga.Z_GruppOfferta__c){
                                if(myRiga.Prezzo_Netto__c){
                                    totListinoPN +=(myRiga.Z_PrezzoListinoStandard__c*myRiga.Z_Quantity__c);
                                    totListinoPNGG += (myRiga.Z_ListinoGG__c*myRiga.Z_Quantity__c);

                                }
                            }
                        }

                        gruppo.totaleListinoPrezzoNetto =totListinoPN;
                        gruppo.totaleListinoPrezzoNettoGG =totListinoPNGG;

                        if(myWr.tipoPreventivo=='Ceb quadri speciali'){
                            gruppo.listCRO = new List<custRigaOff>();
                            for(Z_RigaOfferta__c myRiga : righe2Show){
                                if(myGroup.Id == myRiga.Z_GruppOfferta__c){

                                    custRigaOff riga =null;
                                    if(myWr.bWantGestioneLotti){//gruppo.bGestioneLotti &&

                                        if(myRiga.Z_PrezzoLotto1__c==null || myRiga.Z_PrezzoLotto1__c==0){riga = new custRigaOff(myRiga,0,offCS);gruppo.listCRO.add(riga);}
                                        if(myRiga.Z_PrezzoLotto1__c!=null && myRiga.Z_PrezzoLotto1__c!=0){riga = new custRigaOff(myRiga,1,offCS);gruppo.listCRO.add(riga);}
                                        if(myRiga.Z_PrezzoLotto2__c!=null && myRiga.Z_PrezzoLotto2__c!=0){riga = new custRigaOff(myRiga,2,offCS);gruppo.listCRO.add(riga);}
                                        if(myRiga.Z_PrezzoLotto3__c!=null && myRiga.Z_PrezzoLotto3__c!=0){riga = new custRigaOff(myRiga,3,offCS);gruppo.listCRO.add(riga);}
                                    }
                                    else{
                                        riga = new custRigaOff(myRiga,null,offCS);
                                        gruppo.listCRO.add(riga);
                                    }
                                    gruppo.sTotalePrezzoGGLav += riga.sPrezzoGGLav;
                                }
                            }
                        }
                    }


                    if(myGroup.Z_QuadroMontatoCablato__c){
                        cust.isQMC = true;
                    }
                    if(myWr.tipoPreventivo == 'Quadri' && myGroup.Z_QuadroMontatoCablato__c){
                        cust.viewNumQuadri = true;
                        viewNumQuadriPrev = true;
                    }

                    //IF(AND(cust.bDettaglioArticoli,OR(AND(cust.bNote,AND(gruppo.note!='',gruppo.note!=null)),cust.bVisualizzaArticoli)),'','displayNoneClass')

                    if(cust.bDettaglioArticoli && (cust.bVisualizzaArticoli || (cust.bNote && String.isNotBlank(gruppo.note)))){
                        //myList.add(gruppo);
                        cust.listGruppoOfferta.add(gruppo);
                    }

                    cust.listTotOff.add(new CustTotOff(myGroup, isCliente));//MRicotta BICSWT-1245 aggiunto parametro isCliente
                }
            }


            for(CustTotOff cto: cust.listTotOff){
                Z_Gruppo_offerta__c tmpgrpOff = cto.grpOff;
                //QUESTO QUI
                //cust.totList += isCliente? tmpgrpOff.Z_TotQMC_TotaleListino__c: tmpgrpOff.Z_TotQMC_ListinoGG__c;
                if(tmpgrpOff.Z_QuadroMontatoCablato__c && isCliente && (tmpgrpOff.Z_Offerta__r.Z_Stato__c == 'Ordine Acquisito' || tmpgrpOff.Z_Offerta__r.Z_Stato__c == 'In Offerta')) {
                    Decimal totPrezzo = tmpgrpOff.Z_TotNettoIQ__c != 0 ? tmpgrpOff.Z_TotNettoIQ__c - ((tmpgrpOff.Z_TotNettoIQ__c*tmpgrpOff.Z_ScontoTotale__c)/100) : 0;
                    System.debug('Z_TotNettoIQ__c '+tmpgrpOff.Z_TotNettoIQ__c );
                    System.debug('Z_ScontoTotale__c '+tmpgrpOff.Z_ScontoTotale__c );
                    System.debug('totPrezzo '+totPrezzo );
                    System.debug('cust.totVend '+cust.totVend );
                    cust.totVend += totPrezzo;
                }else{
                    cust.totVend += (isCliente? tmpgrpOff.Z_TotQuadri_NettoIQ__c : tmpgrpOff.Z_TotQuadri_NettoGG__c);
                }
                System.debug('cust.totVend '+cust.totVend );
                cust.totTrasf += (isCliente? tmpgrpOff.Z_TotQMC_PrezzoTrasfIQ__c : tmpgrpOff.Z_TotQMC_PrezzoTrasform__c);
                cust.totalePrezzoNetto += (isCliente? tmpgrpOff.TotalePrezzoNetto__c : tmpgrpOff.TotalePrezzoNettoGG__c);

                if(tmpgrpOff.Z_QuadroMontatoCablato__c){
                    Decimal prezzoTras = 0;
                    Decimal prezzoTotale = 0;
                    Decimal totaleNoPrezzoNetto = 0;
                    if(isCliente){
                        if(tmpgrpOff.Z_TotQMC_PrezzoTrasfIQ__c != null){
                            prezzoTras = tmpgrpOff.Z_TotQMC_PrezzoTrasfIQ__c;
                        }
                        if(tmpgrpOff.Z_TotQMC_TotaleListino__c != null){
                            prezzoTotale = tmpgrpOff.Z_TotQMC_TotaleListino__c;
                        }
                        if(tmpgrpOff.TotaleNoPrezzoNetto__c != null){
                            totaleNoPrezzoNetto = tmpgrpOff.TotaleNoPrezzoNetto__c*(tmpgrpOff.Z_Quantita__c!=null?tmpgrpOff.Z_Quantita__c:0);
                        }

                    }
                    else{
                        if(tmpgrpOff.Z_TotQMC_PrezzoTrasform__c != null){
                            prezzoTras = tmpgrpOff.Z_TotQMC_PrezzoTrasform__c;
                        }
                        if(tmpgrpOff.Z_TotQMC_ListinoGG__c != null){
                            prezzoTotale = tmpgrpOff.Z_TotQMC_ListinoGG__c;
                        }
                        if(tmpgrpOff.TotaleNoPrezzoNettoGG__c != null){
                            totaleNoPrezzoNetto = tmpgrpOff.TotaleNoPrezzoNettoGG__c*(tmpgrpOff.Z_Quantita__c!=null?tmpgrpOff.Z_Quantita__c:0);
                        }
                    }

                    cust.totList += prezzoTras+prezzoTotale;

                    //MRicotta BICSWT-1245 Nel caso IQ e di un preventivo negoziato si utilizza il Totale Netto IQ altrimenti si continua con la vecchia logica
                    if(isCliente && (tmpgrpOff.Z_Offerta__r.Z_Stato__c == 'Ordine Acquisito' || tmpgrpOff.Z_Offerta__r.Z_Stato__c == 'In Offerta')){
                        Decimal totPrezzo = tmpgrpOff.Z_TotNettoIQ__c != 0 ? tmpgrpOff.Z_TotNettoIQ__c - ((tmpgrpOff.Z_TotNettoIQ__c*tmpgrpOff.Z_ScontoTotale__c)/100) : 0;
                        cust.totaleNoPrezzoNetto += totPrezzo;
                    }else{
                        cust.totaleNoPrezzoNetto += prezzoTras+totaleNoPrezzoNetto;
                    }

                }
                else{
                    cust.totList += isCliente? tmpgrpOff.Z_TotQMC_TotaleListino__c: tmpgrpOff.Z_TotQMC_ListinoGG__c;
                    cust.totaleNoPrezzoNetto += (isCliente? tmpgrpOff.TotaleNoPrezzoNetto__c : tmpgrpOff.TotaleNoPrezzoNettoGG__c);
                }




/*
    if(grpOff.Z_QuadroMontatoCablato__c){
        Decimal prezzoTras = 0;
        Decimal prezzoTotale = 0;
        if(grpOff.Z_TotQMC_PrezzoTrasform__c != null){
            prezzoTras = grpOff.Z_TotQMC_PrezzoTrasform__c;
        }
        if(grpOff.Z_TotQMC_ListinoGG__c != null){
            prezzoTotale = grpOff.Z_TotQMC_ListinoGG__c;
        }
        return prezzoTras+prezzoTotale!=0? StringUtilities.formatDecimali(2, (Double)(prezzoTras+prezzoTotale)):'';
    }

*/

/*
    if(grpOff.Z_QuadroMontatoCablato__c){
        Decimal prezzoTras = 0;
        Decimal prezzoTotale = 0;
        if(grpOff.Z_TotQMC_PrezzoTrasfIQ__c != null){
            prezzoTras = grpOff.Z_TotQMC_PrezzoTrasfIQ__c;
        }
        if(grpOff.Z_TotQMC_TotaleListino__c != null){
            prezzoTotale = grpOff.Z_TotQMC_TotaleListino__c;
        }
        return prezzoTras+prezzoTotale!=0? StringUtilities.formatDecimali(2, (Double)(prezzoTras+prezzoTotale)):'';
    }

*/



            }

            listOff.add(cust);

            countCicle++;
        }

        for(CustOfferta myOff : listOff){
            system.debug('LATRAP myOff! ' + myOff);
            if((myOff.tipoPreventivo=='Ceb quadri speciali' && !myOff.bWantGestioneLotti) || myOff.tipoPreventivo!='Ceb quadri speciali'){
                if(myOff.bListino){
                    listFin += myOff.totList;
                    if(myOff.bPrezzoFinale){
                        prezFin += myOff.totVend;
                    }

                } else {
                    if(myOff.bPrezzoFinale){
                        system.debug('entro ');
                        prezFin += myOff.totVend;
                    }
                }
            }
        }

        sPrezFin = prezFin>0?StringUtilities.formatDecimali(4, (Double)prezFin):'';
        sListFin = listFin>0?StringUtilities.formatDecimali(4, (Double)listFin):'';

    }

    public class custOfferta{
        public Z_Offerta__c off{get; set;}
        public String idPreventivo{get;set;}
        public String nomePreventivo{get;set;}
        public String codicePreventivo{get; set;} //LaTrap BICSWT-783
        public String tipoPreventivo{get;set;}
        public String tipoAggregazione{get;set;}
        public String nomeListino{get;set;}
        public String normativaQuadri{get;set;}
        public String sTrasporto{get;set;}
        public String sTipoImballo{get;set;}
        public String nota{get;set;}
        public String sTotNumQMC{get;set;}
        public String versionePreventivo{get;set;}


        public Boolean bScontoFinale{get;set;}
        public Boolean bQuantitaMinima{get;set;}
        public Boolean bQuantita{get;set;}
        public Boolean bPrezzoFinale{get;set;}
        public Boolean bNonFruibile{get;set;}
        public Boolean bListino{get;set;}
        public Boolean bTrasformazione{get;set;}
        public Boolean bPosizione{get;set;}
        public Boolean bWantGestioneLotti{get;set;}

        public Boolean bDettaglioArticoli{get;set;}
        public Boolean bSommarioQuadri{get;set;}
        public Boolean bNote{get;set;}
        public Boolean bPrezzoNetto{get;set;}
        public Boolean bVisualizzaPrezzoElenco{get;set;}
        public Boolean bVisualizzaArticoli{get;set;}

        public Boolean viewNumQuadri{get;set;}
        public Boolean isQMC{get;set;}
        public Boolean isVariante{get;set;}
        public Boolean hideIntestGruppoDettArt{get;set;}
        public Boolean atLeast1PN{get;set;}
        public Boolean atLeast1NPN{get;set;}


        public List<gruppoPrev> listGruppoOfferta{get;set;}
        public List<CustTotOff> listTotOff{get; set;}

        //public List<CustGrpOff> listGrpOff{get; set;}


        public decimal totList{get; set;}
        public String sTotList{get{return totList!=null? StringUtilities.formatDecimali(4, (Double)totList):'';}}
        public decimal totVend{get; set;}

        public String sTotVend{get{return totVend!=null? StringUtilities.formatDecimali(4, (Double)totVend):'';}}
        public String sTotPrezzoNetto{get{return totVend!=null? StringUtilities.formatDecimali(4, (Double)totVend):'';}}
        //TotalePrezzoNetto__c
        public decimal totTrasf{get; set;}
        public String sSconto{get{
            decimal prezzoListino = totList!=null? totList: 0;
            decimal prezzoVendita = totVend!=null? totVend: 0;
            decimal prezzoTrasformazione = totTrasf!=null? totTrasf: 0;
            decimal sconto = prezzoListino==0? 0 : (prezzoListino-prezzovendita + prezzoTrasformazione)/prezzoListino;
            sconto = Offerta_Utils.arrotondaSconto(sconto, 2)*100;
            return StringUtilities.formatDecimali(2,(Double)sconto);
        }
        }
        //public String sTotNumQMC{get{return off.Z_Num_QMC__c!=null?	StringUtilities.formatDecimali(0, (Double)off.Z_Num_QMC__c):'';}}
        public decimal costoTrasp{get; set;}
        public String costoTraspostoC{get{return costoTrasp!=null? StringUtilities.formatDecimali(4, (Double)costoTrasp):'0,0';}}
        public decimal costoImb{get; set;}
        public String costoImballaggioC{get{return costoImb!=null?StringUtilities.formatDecimali(4, (Double)costoImb):'0,0';}}

        public decimal totalePrezzoNetto{get; set;}
        public decimal totaleNoPrezzoNetto{get; set;}
        public String sTotalePrezzoNetto{get{return totalePrezzoNetto!=null? StringUtilities.formatDecimali(4, (Double)totalePrezzoNetto):'0,0';}}
        public String sTotaleNoPrezzoNetto{get{return totaleNoPrezzoNetto!=null? StringUtilities.formatDecimali(4, (Double)totaleNoPrezzoNetto):'0,0';}}


        public String sTotDeiTotPrezzi{get{
            Double totPrezziNetti = totalePrezzoNetto!=null?totalePrezzoNetto:0;
            Double totNoPrezziNetti = totaleNoPrezzoNetto!=null?totaleNoPrezzoNetto:0;
            return StringUtilities.formatDecimali(4, (Double)totPrezziNetti+totNoPrezziNetti);
        }}




    }
    public class gruppoPrev{


        public Boolean atLeast1NPN {get;set;}
        public Boolean atLeast1PN {get;set;}
        public String idPreventivo{get;set;}
        public String idGruppo{get;set;}
        public String nomeGruppo{get;set;}
        public String note{get;set;}
        public String odl {get;set;}
        public String descrizioneGruppo{get;set;}
        public Double totaleListinoPrezzoNetto{get;set;}
        public Double totaleListinoPrezzoNettoGG{get;set;}

        public String sTotaleListinoPrezzoNetto{get{return totaleListinoPrezzoNetto!=null? StringUtilities.formatDecimali(4, (Double)totaleListinoPrezzoNetto):'';}set;}
        public String sTotaleListinoPrezzoNettoGG{get{return totaleListinoPrezzoNettoGG!=null? StringUtilities.formatDecimali(4, (Double)totaleListinoPrezzoNettoGG):'';}set;}

        public String descrizioneArticolo{get;set;}
        public Z_Gruppo_offerta__c grpOff{get; set;}

        public String sTotVendQMC{get{if(grpOff.Z_Offerta__r.Z_Stato__c==Cost.OFFERTA_STAGE_InLavorazione)
            return grpOff.Z_TotQMC_PrezzoVendita__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.Z_TotQMC_PrezzoVendita__c):'';
        else return grpOff.Z_TotQMC_PrezzoFTC__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.Z_TotQMC_PrezzoFTC__c):'';}}
        public String sTotVend{get{return grpOff.Z_TotaleFTC__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.Z_TotaleFTC__c):'';}}
        public String sTotList{get{return grpOff!=null? StringUtilities.formatDecimali(4, (Double)grpOff.Z_TotaleListino__c):'';}}

        public String sTotListQMC{get{return grpOff.Z_TotQMC_TotaleListino__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.Z_TotQMC_TotaleListino__c):'';}}
        public String sSconto{get{if(grpOff.Z_Offerta__r.Z_Stato__c==Cost.OFFERTA_STAGE_InLavorazione)
            return grpOff.Z_Sconto__c!=null? StringUtilities.formatDecimali(2, (Double)grpOff.Z_Sconto__c):'';
        else return grpOff.Z_ScontoTotale__c!=null? StringUtilities.formatDecimali(2, (Double)grpOff.Z_ScontoTotale__c):'';}}
        public String sCostMont{get{return grpOff.Z_CostoMontaggio__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.Z_CostoMontaggio__c):'';}}
        public String sTotQMC{get {return grpOff.Z_Totale_QMC__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.Z_Totale_QMC__c):'';}}



        decimal sTotalePrezzoGGLav;
        public String   sTotalePrezzoGG {get{if(grpOff.Z_Offerta__r.Z_Stato__c==Cost.OFFERTA_STAGE_InLavorazione){
            decimal qtaGrp = (grpOff.Z_Quantita__c!=null? grpOff.Z_Quantita__c : 1);
            return sTotalePrezzoGGLav!=null? StringUtilities.formatDecimali(4, (Double) (qtaGrp * sTotalePrezzoGGLav)) : '';}
        else return StringUtilities.formatDecimali(4, (Double) grpOff.Z_TotQMC_GGCommerciale__c);}}
        public String   sTotalePrezzoGGUnit {get{if(grpOff.Z_Offerta__r.Z_Stato__c==Cost.OFFERTA_STAGE_InLavorazione)
            return sTotalePrezzoGGLav!=null? StringUtilities.formatDecimali(4, (Double) sTotalePrezzoGGLav) : '';
        else return StringUtilities.formatDecimali(4, (Double) grpOff.Z_Totale_GG_Commerciale__c);}}
        public String   sPrezzoNettoFTC {get{if(grpOff.Z_Offerta__r.Z_Stato__c==Cost.OFFERTA_STAGE_InLavorazione)
            return grpOff.Z_TotQMC_PrezzoVendita__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.Z_TotQMC_PrezzoVendita__c):'';
        else return StringUtilities.formatDecimali(4, (Double)grpOff.Z_TotQMC_PrezzoFTC__c);}}
        public String	sPrezzoNettoFTCUnit{get{if(grpOff.Z_Offerta__r.Z_Stato__c==Cost.OFFERTA_STAGE_InLavorazione)
            return grpOff.Z_TotaleVendita__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.Z_TotaleVendita__c):'';
        else return StringUtilities.formatDecimali(4, (Double)grpOff.Z_TotaleFTC__c);}}
        public String sQta	{get{ return (grpOff.Z_Quantita__c!=null? StringUtilities.formatDecimali(0, (Double)grpOff.Z_Quantita__c): '1');}}

        public List<custRigaOff> listCRO{get; set;}

        public Boolean bGestioneLotti{get;set;}


        public String sTotDeiTotListQMC_GG{get {
            if(grpOff.Z_QuadroMontatoCablato__c){
                Decimal prezzoTras = 0;
                Decimal prezzoTotale = 0;
                if(grpOff.Z_TotQMC_PrezzoTrasform__c != null){
                    prezzoTras = grpOff.Z_TotQMC_PrezzoTrasform__c;
                }
                if(grpOff.Z_TotQMC_ListinoGG__c != null){
                    prezzoTotale = grpOff.Z_TotQMC_ListinoGG__c;
                }
                return prezzoTras+prezzoTotale!=0? StringUtilities.formatDecimali(4, (Double)(prezzoTras+prezzoTotale)):'';
            }
            else{
                return grpOff.Z_TotQMC_ListinoGG__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.Z_TotQMC_ListinoGG__c):'';
            }

        }
        }
        public String sTotDeiTotListQMC{get { if(grpOff.Z_QuadroMontatoCablato__c){
            Decimal prezzoTras = 0;
            Decimal prezzoTotale = 0;
            if(grpOff.Z_TotQMC_PrezzoTrasfIQ__c != null){
                prezzoTras = grpOff.Z_TotQMC_PrezzoTrasfIQ__c;
            }
            if(grpOff.Z_TotQMC_TotaleListino__c != null){
                prezzoTotale = grpOff.Z_TotQMC_TotaleListino__c;
            }
            return prezzoTras+prezzoTotale!=0? StringUtilities.formatDecimali(4, (Double)(prezzoTras+prezzoTotale)):'';
        }
        else{
            return grpOff.Z_TotQMC_TotaleListino__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.Z_TotQMC_TotaleListino__c):'';
        }
            //return
            //return grpOff.Z_TotQMC_TotaleListino__c!=null? StringUtilities.formatDecimali(2, (Double)grpOff.Z_TotQMC_TotaleListino__c):'';
        }
        }
        public String sTotDeiTotListQMCNPN{get { if(grpOff.Z_QuadroMontatoCablato__c){
            Decimal prezzoTras = 0;
            Decimal prezzoTotale = 0;
            if(grpOff.Z_TotQMC_PrezzoTrasfIQ__c != null){
                prezzoTras = grpOff.Z_TotQMC_PrezzoTrasfIQ__c;
            }
            if(grpOff.Z_TotQMC_TotaleListino__c != null){
                prezzoTotale = grpOff.Z_TotQMC_TotaleListino__c;
            }
            return prezzoTras+prezzoTotale!=0? StringUtilities.formatDecimali(4, (Double)(prezzoTras+prezzoTotale-totaleListinoPrezzoNetto)):'';
        }
        else{
            if(grpOff.Z_TotQMC_TotaleListino__c!=null && grpOff.Z_TotQMC_TotaleListino__c==0){
                return '0';
            } else {
                system.debug('LATRAP totaleListinoPrezzoNetto ' + totaleListinoPrezzoNetto);
                return grpOff.Z_TotQMC_TotaleListino__c!=null? StringUtilities.formatDecimali(4, (Double)(grpOff.Z_TotQMC_TotaleListino__c-totaleListinoPrezzoNetto)):'';
            }

        }
            //return
            //return grpOff.Z_TotQMC_TotaleListino__c!=null? StringUtilities.formatDecimali(2, (Double)grpOff.Z_TotQMC_TotaleListino__c):'';
        }
        }
        public String sTotDeiTotListQMCNPN_GG{get {
            if(grpOff.Z_QuadroMontatoCablato__c){
                Decimal prezzoTras = 0;
                Decimal prezzoTotale = 0;
                if(grpOff.Z_TotQMC_PrezzoTrasform__c != null){
                    prezzoTras = grpOff.Z_TotQMC_PrezzoTrasform__c;
                }
                if(grpOff.Z_TotQMC_ListinoGG__c != null){
                    prezzoTotale = grpOff.Z_TotQMC_ListinoGG__c;
                }
                return prezzoTras+prezzoTotale!=0? StringUtilities.formatDecimali(4, (Double)(prezzoTras+prezzoTotale-totaleListinoPrezzoNettoGG)):'';
            }
            else{

                if(grpOff.Z_TotQMC_ListinoGG__c!=null && grpOff.Z_TotQMC_ListinoGG__c==0){
                    return '0';
                } else {
                    return grpOff.Z_TotQMC_ListinoGG__c!=null? StringUtilities.formatDecimali(4, (Double)(grpOff.Z_TotQMC_ListinoGG__c-totaleListinoPrezzoNetto)):'';
                }



            }

        }
        }
        public String sTotPrezziNetti{get{return grpOff.TotalePrezzoNetto__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.TotalePrezzoNetto__c):'';}set;}
        public String sTotPrezziNettiGG{get{return grpOff.TotalePrezzoNettoGG__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.TotalePrezzoNettoGG__c):'';}set;}
        public String sTotNoPrezziNetti{get{return grpOff.TotaleNoPrezzoNetto__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.TotaleNoPrezzoNetto__c):'';}set;}
        public String sTotNoPrezziNettiGG{get{return grpOff.TotaleNoPrezzoNettoGG__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.TotaleNoPrezzoNettoGG__c):'';}set;}



        public String sCebTotDeiTotVendQMC_GG{get{return grpOff.Z_TotaleGG__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.Z_TotaleGG__c):'';}}

        public String sCebTotDeiTotVendQMC{get{return grpOff.Z_TotNettoIQ__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.Z_TotNettoIQ__c):'';}}


        public String sTotDeiTotVendQMC_GG{get{return grpOff.Z_TotQuadri_NettoGG__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.Z_TotQuadri_NettoGG__c):'';}}
        public String sTotDeiTotVendQMC{get{return grpOff.Z_TotQuadri_NettoIQ__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.Z_TotQuadri_NettoIQ__c):'';}}

    }
    public class CustTotOff{
        public Z_Gruppo_offerta__c grpOff{get; set;}
		public Boolean isCliente{get; set;}
        public String sTotVendQMC{get{return grpOff.Z_TotQuadri_NettoIQ__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.Z_TotQuadri_NettoIQ__c):'';}}
        public String sTotVend{get{return grpOff.Z_TotaleFTC__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.Z_TotaleFTC__c):'';}}
        //QUESTO QUI
        public String sTotListQMC{get { if(grpOff.Z_QuadroMontatoCablato__c){
            Decimal prezzoTras = 0;
            Decimal prezzoTotale = 0;
            if(grpOff.Z_TotQMC_PrezzoTrasfIQ__c != null){
                prezzoTras = grpOff.Z_TotQMC_PrezzoTrasfIQ__c;
            }
            if(grpOff.Z_TotQMC_TotaleListino__c != null){
                prezzoTotale = grpOff.Z_TotQMC_TotaleListino__c;
            }
            return prezzoTras+prezzoTotale!=0? StringUtilities.formatDecimali(4, (Double)(prezzoTras+prezzoTotale)):'';
        }
        else{
            return grpOff.Z_TotQMC_TotaleListino__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.Z_TotQMC_TotaleListino__c):'';
        }
            //return
            //return grpOff.Z_TotQMC_TotaleListino__c!=null? StringUtilities.formatDecimali(2, (Double)grpOff.Z_TotQMC_TotaleListino__c):'';
        }
        }
        public String sRTotaleNoPrezzoNetto{get{
            if(grpOff.Z_QuadroMontatoCablato__c){
                Decimal prezzoTras = 0;
                Decimal prezzoTotale = 0;
                
                if(isCliente && (grpOff.Z_Offerta__r.Z_Stato__c == 'Ordine Acquisito' || grpOff.Z_Offerta__r.Z_Stato__c == 'In Offerta')){//MRicotta BICSWT-1245
                    Decimal totPrezzo = grpOff.Z_TotNettoIQ__c != 0 ? grpOff.Z_TotNettoIQ__c - ((grpOff.Z_TotNettoIQ__c*grpOff.Z_ScontoTotale__c)/100) : 0;
                    return totPrezzo != 0 ? StringUtilities.formatDecimali(4, (Double)(totPrezzo)) : '';
                }
                if(grpOff.Z_TotQMC_PrezzoTrasfIQ__c != null){
                    prezzoTras = grpOff.Z_TotQMC_PrezzoTrasfIQ__c;
                }
                if(grpOff.TotaleNoPrezzoNetto__c != null){
                    prezzoTotale = grpOff.TotaleNoPrezzoNetto__c*(grpOff.Z_Quantita__c!=null?grpOff.Z_Quantita__c:0);
                }
                
                return prezzoTras+prezzoTotale!=0? StringUtilities.formatDecimali(4, (Double)(prezzoTras+prezzoTotale)):'';
            }
            else{

                return grpOff.TotaleNoPrezzoNetto__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.TotaleNoPrezzoNetto__c):'';
            }

        }
        }
        public String sRTotaleNoPrezzoNettoGG{get{
            if(grpOff.Z_QuadroMontatoCablato__c){
                Decimal prezzoTras = 0;
                Decimal prezzoTotale = 0;
                if(isCliente && (grpOff.Z_Offerta__r.Z_Stato__c == 'Ordine Acquisito' || grpOff.Z_Offerta__r.Z_Stato__c == 'In Offerta')){//MRicotta BICSWT-1245
                    Decimal totPrezzo = grpOff.Z_TotNettoIQ__c != 0 ? grpOff.Z_TotNettoIQ__c - ((grpOff.Z_TotNettoIQ__c*grpOff.Z_ScontoTotale__c)/100) : 0;
                    return totPrezzo != 0 ? StringUtilities.formatDecimali(4, (Double)(totPrezzo)) : '';
                }
                if(grpOff.Z_TotQMC_PrezzoTrasform__c != null){
                    prezzoTras = grpOff.Z_TotQMC_PrezzoTrasform__c;
                }
                if(grpOff.TotaleNoPrezzoNettoGG__c != null){
                    prezzoTotale = grpOff.TotaleNoPrezzoNettoGG__c*(grpOff.Z_Quantita__c!=null?grpOff.Z_Quantita__c:0);
                }
                return prezzoTras+prezzoTotale!=0? StringUtilities.formatDecimali(4, (Double)(prezzoTras+prezzoTotale)):'';
            }
            else{
                return grpOff.TotaleNoPrezzoNettoGG__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.TotaleNoPrezzoNettoGG__c):'';}

        }

        }


        public String sRTotalePrezzoNetto{get{return grpOff.TotalePrezzoNetto__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.TotalePrezzoNetto__c):'';}}







        public String sRTotalePrezzoNettoGG{get{return grpOff.TotalePrezzoNettoGG__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.TotalePrezzoNettoGG__c):'';}}





        public String sPrezzoTrasf{get {return grpOff.Z_TotQMC_PrezzoTrasfIQ__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.Z_TotQMC_PrezzoTrasfIQ__c):'';}}
        public String sPrezzoTrasf_GG{get {return grpOff.Z_TotQMC_PrezzoTrasform__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.Z_TotQMC_PrezzoTrasform__c):'';}}
        public String sSconto{get {if(grpOff.Z_Offerta__r.Z_Stato__c==Cost.OFFERTA_STAGE_InLavorazione)
            return grpOff.Z_Sconto__c!=null? StringUtilities.formatDecimali(2, (Double)grpOff.Z_Sconto__c):'';
        else return grpOff.Z_ScontoTotale__c!=null?StringUtilities.formatDecimali(2, (Double)grpOff.Z_ScontoTotale__c):'';}}
        public String sCostMont{get {return grpOff.Z_CostoMontaggio__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.Z_CostoMontaggio__c):'';}}
        public String sTotQMC{get {return grpOff.Z_Totale_QMC__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.Z_Totale_QMC__c):'';}}
        //QUESTO QUI
        public String sTotListQMC_GG{get {
            if(grpOff.Z_QuadroMontatoCablato__c){
                Decimal prezzoTras = 0;
                Decimal prezzoTotale = 0;
                if(grpOff.Z_TotQMC_PrezzoTrasform__c != null){
                    prezzoTras = grpOff.Z_TotQMC_PrezzoTrasform__c;
                }
                if(grpOff.Z_TotQMC_ListinoGG__c != null){
                    prezzoTotale = grpOff.Z_TotQMC_ListinoGG__c;
                }
                return prezzoTras+prezzoTotale!=0? StringUtilities.formatDecimali(4, (Double)(prezzoTras+prezzoTotale)):'';
            }
            else{
                return grpOff.Z_TotQMC_ListinoGG__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.Z_TotQMC_ListinoGG__c):'';
            }

        }
        }
        public String sTotVendQMC_GG{get{return grpOff.Z_TotQuadri_NettoGG__c!=null? StringUtilities.formatDecimali(4, (Double)grpOff.Z_TotQuadri_NettoGG__c):'';}}
        public String sScontoGG {get {if(grpOff.Z_Offerta__r.Z_Stato__c==Cost.OFFERTA_STAGE_InLavorazione)
            return grpOff.Z_ScontoGG__c!=null? StringUtilities.formatDecimali(2, (Double)grpOff.Z_ScontoGG__c):'';
        else return grpOff.Z_ScontoTotaleGG__c!=null? StringUtilities.formatDecimali(2, (Double)grpOff.Z_ScontoTotaleGG__c):'';}}

        public String sRTotalePrezziGG{get{

            Double totPrezzoNetto = grpOff.TotalePrezzoNettoGG__c!=null?grpOff.TotalePrezzoNettoGG__c:0;
            Double totNoPrezzoNetto = 0;

            if(grpOff.Z_QuadroMontatoCablato__c){
                Decimal prezzoTras = 0;
                Decimal prezzoTotale = 0;
                if(grpOff.Z_TotQMC_PrezzoTrasform__c != null){
                    prezzoTras = grpOff.Z_TotQMC_PrezzoTrasform__c;
                }
                if(grpOff.TotaleNoPrezzoNettoGG__c != null){
                    prezzoTotale = grpOff.TotaleNoPrezzoNettoGG__c;
                }
                totNoPrezzoNetto = prezzoTras+prezzoTotale;
            }
            else{
                totNoPrezzoNetto = grpOff.TotaleNoPrezzoNettoGG__c!=null? grpOff.TotaleNoPrezzoNettoGG__c:0;

            }

            Double totPrezzi = totPrezzoNetto+totNoPrezzoNetto;
            return StringUtilities.formatDecimali(4, (Double)totPrezzi);
        }
        }
        public String sRTotalePrezzi{get{
            Double totPrezzoNetto = grpOff.TotalePrezzoNetto__c!=null?grpOff.TotalePrezzoNetto__c:0;
            Double totNoPrezzoNetto = 0;
            if(grpOff.Z_QuadroMontatoCablato__c){
                Decimal prezzoTras = 0;
                Decimal prezzoTotale = 0;
                if(grpOff.Z_TotQMC_PrezzoTrasform__c != null){
                    prezzoTras = grpOff.Z_TotQMC_PrezzoTrasform__c;
                }
                if(grpOff.TotaleNoPrezzoNetto__c != null){
                    prezzoTotale = grpOff.TotaleNoPrezzoNetto__c;
                }
                totNoPrezzoNetto = prezzoTras+prezzoTotale;
            }
            else{

                totNoPrezzoNetto= grpOff.TotaleNoPrezzoNetto__c!=null? grpOff.TotaleNoPrezzoNetto__c : 0;
            }

            Double totPrezzi = totPrezzoNetto+totNoPrezzoNetto;
            return StringUtilities.formatDecimali(4, (Double)totPrezzi);
        }
        }


        public CustTotOff(Z_Gruppo_offerta__c grpOff){
            this.grpOff = grpOff;
        }

        //MRicotta BICSWT-1245
        public CustTotOff(Z_Gruppo_offerta__c grpOff, Boolean isCliente){
            this.grpOff = grpOff;
            this.isCliente = isCliente;
        }
    }
    public class custRigaOff{
        public Z_RigaOfferta__c rigaOff{get;set;}
        public String sPrezzoListino{get{return rigaOff.Z_PrezzoListinoStandard__c!=null? StringUtilities.formatDecimali(4, (Double)rigaOff.Z_PrezzoListinoStandard__c):'';}}
        public String sQta{get{return rigaOff.Z_Quantity__c!=null? String.valueOf(rigaOff.Z_Quantity__c):'';}}
        public String sQtaMinAcq{get{return rigaOff.Z_QtaMinAcq__c!=null? String.valueOf(rigaOff.Z_QtaMinAcq__c):'';}}
        public String sSconto{get{if(rigaOff.Z_Offerta__r.Z_Stato__c==Cost.OFFERTA_STAGE_InLavorazione){
            decimal prezzoListino = rigaOff.Z_PrezzoListino__c!=null? rigaOff.Z_PrezzoListino__c: 0;
            decimal prezzoVendita = rigaOff.Z_PrezzoVendita__c!=null? rigaOff.Z_PrezzoVendita__c: 0;
            decimal sconto = prezzoListino==0? 0 : ((prezzoListino-prezzovendita)/prezzoListino);
            sconto = Offerta_Utils.arrotondaSconto(sconto, 2)*100;
            return StringUtilities.formatDecimali(2,(Double)sconto);}
        else return rigaOff.Z_ScontoTotale__c!=null? StringUtilities.formatDecimali(2, (Double)rigaOff.Z_ScontoTotale__c):'';}}
        public String sScontoGG{get{if(rigaOff.Z_Offerta__r.Z_Stato__c==Cost.OFFERTA_STAGE_InLavorazione){
            decimal prezzoListino = rigaOff.Z_ListinoGG__c!=null? rigaOff.Z_ListinoGG__c: 0;
            decimal prezzoVendita = rigaOff.Z_PrezzoGG__c!=null? rigaOff.Z_PrezzoGG__c: 0;
            decimal sconto = prezzoListino==0? 0 : (prezzoListino-prezzovendita)/prezzoListino;
            sconto = Offerta_Utils.arrotondaSconto(sconto, 2)*100;
            return StringUtilities.formatDecimali(2,(Double)sconto);}
        else return rigaOff.Z_ScontoTotaleGG__c!=null? StringUtilities.formatDecimali(2, (Double)rigaOff.Z_ScontoTotaleGG__c):'';}}
        public String sTotPrezComm{
            get{
                if(rigaOff.Z_Offerta__r.Z_Stato__c==Cost.OFFERTA_STAGE_InLavorazione){
                    system.debug('ENTER');
                    return rigaOff.Z_TotaleVendita__c!=null?StringUtilities.formatDecimali(4, (Double)rigaOff.Z_TotaleVendita__c):'';
                }
                else return rigaOff.Z_TotalePrezzoCommerciale__c!=null? StringUtilities.formatDecimali(4, (Double)rigaOff.Z_TotalePrezzoCommerciale__c):'';

            }
        }

        public String sTotPrezCommLotti{
            get{
                String retVal; decimal price; decimal qta = qtaRiga; decimal scontoComm = (rigaOff.Z_ScontoCommerciale__c!=null? rigaOff.Z_ScontoCommerciale__c : 0);
                if(numLotto==1){
                    system.debug('numLotto==1');
                    retVal = (rigaOff.Z_PrezzoLotto1__c!=null? StringUtilities.formatDecimali(4, (Double) (qta * rigaOff.Z_PrezzoLotto1__c)):'');
                }else if(numLotto==2){
                    system.debug('numLotto==2');
                    retVal = (rigaOff.Z_PrezzoLotto2__c!=null? StringUtilities.formatDecimali(4, (Double) (qta * rigaOff.Z_PrezzoLotto2__c)):'');
                }else if(numLotto==3){
                    system.debug('numLotto==3');
                    retVal = (rigaOff.Z_PrezzoLotto3__c!=null? StringUtilities.formatDecimali(4, (Double)(qta * rigaOff.Z_PrezzoLotto3__c)):'');
                }else if(numLotto==0){
                    system.debug('numLotto==0');
                    if(rigaOff.Z_Offerta__r.Z_Stato__c==Cost.OFFERTA_STAGE_InLavorazione){
                        system.debug('InLavorazione');
                        retVal = rigaOff.Z_TotaleVendita__c!=null? StringUtilities.formatDecimali(4, (Double) rigaOff.Z_TotaleVendita__c):'';
                    }
                    else retVal = rigaOff.Z_TotalePrezzoCommerciale__c!=null? StringUtilities.formatDecimali(4, (Double)rigaOff.Z_TotalePrezzoCommerciale__c):'';
                    system.debug('SECOND ELSE');
                    system.debug('retVal :'+retVal);
                }
                return retVal;

            }
        }

        public String sPrezComm{get{if(rigaOff.Z_Offerta__r.Z_Stato__c==Cost.OFFERTA_STAGE_InLavorazione)
                                            return rigaOff.Z_PrezzoVendita__c!=null? StringUtilities.formatDecimali(4, (Double)rigaOff.Z_PrezzoVendita__c):'';
                                     else return rigaOff.Z_PrezzoCommerciale__c!=null? StringUtilities.formatDecimali(4, (Double)rigaOff.Z_PrezzoCommerciale__c):'';}}
        public String sPrezCommLotti{get{String retVal;
            if(numLotto==1) retVal = (rigaOff.Z_PrezzoLotto1__c!=null? StringUtilities.formatDecimali(4, (Double) rigaOff.Z_PrezzoLotto1__c):'');
            else if(numLotto==2) retVal = (rigaOff.Z_PrezzoLotto2__c!=null? StringUtilities.formatDecimali(4, (Double) rigaOff.Z_PrezzoLotto2__c):'');
            else if(numLotto==3) retVal = (rigaOff.Z_PrezzoLotto3__c!=null? StringUtilities.formatDecimali(4, (Double) rigaOff.Z_PrezzoLotto3__c):'');
            else if(numLotto==0){if(rigaOff.Z_Offerta__r.Z_Stato__c==Cost.OFFERTA_STAGE_InLavorazione) retVal = (rigaOff.Z_PrezzoVendita__c!=null? StringUtilities.formatDecimali(4, (Double)rigaOff.Z_PrezzoVendita__c):'');
            else  retVal = (rigaOff.Z_PrezzoCommerciale__c!=null? StringUtilities.formatDecimali(4, (Double)rigaOff.Z_PrezzoCommerciale__c):'');}
            return retVal;}}
        public String sTotPrezList{get{return rigaOff.Z_TotaleListinoNOQMC__c!=null? StringUtilities.formatDecimali(4, (Double)rigaOff.Z_TotaleListinoNOQMC__c):''; }}
        public String sTotPrezGGFinale{get{String retVal;
            if(numLotto==1) retVal = (rigaOff.Z_PrezzoGGLotto1__c!=null? StringUtilities.formatDecimali(4, (Double)(qtaRiga *rigaOff.Z_PrezzoGGLotto1__c)):'');
            else if(numLotto==2) retVal = (rigaOff.Z_PrezzoGGLotto2__c!=null? StringUtilities.formatDecimali(4, (Double)(qtaRiga *rigaOff.Z_PrezzoGGLotto2__c)):'');
            else if(numLotto==3) retVal = (rigaOff.Z_PrezzoGGLotto3__c!=null? StringUtilities.formatDecimali(4, (Double)(qtaRiga *rigaOff.Z_PrezzoGGLotto3__c)):'');
            else if(numLotto==0) retVal = (rigaOff.Z_Totale_GG_Commerciale__c!=null? StringUtilities.formatDecimali(4, (Double)rigaOff.Z_Totale_GG_Commerciale__c):'');
            system.debug('SECOND ELSE sTotPrezGGFinale');
            system.debug('retVal sTotPrezGGFinale :'+retVal);
            return retVal;
        }}
        public String sPrezGGFinale{get{if(rigaOff.Z_Offerta__r.Z_Stato__c==Cost.OFFERTA_STAGE_InLavorazione)
            return rigaOff.Z_PrezzoGG__c!=null? StringUtilities.formatDecimali(4, (Double)rigaOff.Z_PrezzoGG__c):'';
        else return (rigaOff.Z_Prezzo_GG_Commerciale__c!=null? StringUtilities.formatDecimali(4, (Double)rigaOff.Z_Prezzo_GG_Commerciale__c):'');}}
        public String   sPrezGGFinaleLotti{get{ String retVal;
            if(numLotto==1) retVal = (rigaOff.Z_PrezzoGGLotto1__c!=null? StringUtilities.formatDecimali(4, (Double)rigaOff.Z_PrezzoGGLotto1__c):'');
            else if(numLotto==2) retVal = (rigaOff.Z_PrezzoGGLotto2__c!=null? StringUtilities.formatDecimali(4, (Double)rigaOff.Z_PrezzoGGLotto2__c):'');
            else if(numLotto==3) retVal = (rigaOff.Z_PrezzoGGLotto3__c!=null? StringUtilities.formatDecimali(4, (Double)rigaOff.Z_PrezzoGGLotto3__c):'');
            else if(numLotto==0){retVal = (rigaOff.Z_Prezzo_GG_Commerciale__c!=null? StringUtilities.formatDecimali(4, (Double)rigaOff.Z_Prezzo_GG_Commerciale__c):'');                                                }
            return retVal;}}
        public String sPrezzoListinoGG{get{return (rigaOff.Z_ListinoGG__c!=null? StringUtilities.formatDecimali(4, (Double)rigaOff.Z_ListinoGG__c):'');}}


        public String sPrezzoListinoTotale{get{return rigaOff.Z_PrezzoListinoStandard__c!=null? StringUtilities.formatDecimali(4, (Double)(rigaOff.Z_PrezzoListinoStandard__c*rigaOff.Z_Quantity__c)):'';}}
        public String sPrezzoListinoTotaleGG{get{return rigaOff.Z_ListinoGG__c!=null? StringUtilities.formatDecimali(4, (Double)(rigaOff.Z_ListinoGG__c*rigaOff.Z_Quantity__c)):'';}}


        public String sTotPrezCommGG{get{if(rigaOff.Z_Offerta__r.Z_Stato__c==Cost.OFFERTA_STAGE_InLavorazione)
            return rigaOff.Z_TotalePrezzoGG__c!=null? StringUtilities.formatDecimali(4, (Double)rigaOff.Z_TotalePrezzoGG__c):'';
        else return rigaOff.Z_Totale_GG_Commerciale__c!=null? StringUtilities.formatDecimali(4, (Double)rigaOff.Z_Totale_GG_Commerciale__c):'';}}
        public String sTotPrezListGG{get{return rigaOff.Z_TotaleListinoGG__c!=null?StringUtilities.formatDecimali(4, (Double)rigaOff.Z_TotaleListinoGG__c):'';}}
        public boolean nonForn{get{return rigaOff.Z_NonFornibile__c;}}

        public boolean bPrezzoNetto {get{return rigaOff.Prezzo_Netto__c;}}

        public String sPrezNetto{get{return rigaOff.Prezzo_Netto_IQ__c!=null? StringUtilities.formatDecimali(4, (Double)rigaOff.Prezzo_Netto_IQ__c):'';}}
        public String sPrezNettoGG{get{return rigaOff.Prezzo_Netto_GG__c!=null? StringUtilities.formatDecimali(4, (Double)rigaOff.Prezzo_Netto_GG__c):'';}}

        public String testoLotto{get; set;}
        public integer numLotto{get; set;}
        public String qtaLotto{get; set;}
        decimal qtaRiga;
        public Decimal sPrezzoGGLav {get{ Decimal retVal=0;
            if(numLotto==1) retVal= rigaOff.Z_PrezzoGGLotto1__c!=null? rigaOff.Z_PrezzoGGLotto1__c:0;
            else if(numLotto==2) retVal = rigaOff.Z_PrezzoGGLotto2__c!=null? rigaOff.Z_PrezzoGGLotto2__c:0;
            else if(numLotto==3) retVal = rigaOff.Z_PrezzoGGLotto3__c!=null? rigaOff.Z_PrezzoGGLotto3__c:0;
            else if(numLotto==0) retVal = rigaOff.Z_PrezzoGG__c!=null? rigaOff.Z_PrezzoGG__c:0; return retVal;}}




        public custRigaOff(Z_RigaOfferta__c rigaOff,Integer numLotto,Offerta__c offCS){
            this.rigaOff = rigaOff;
            if(numLotto!=null) this.numLotto=numLotto;
            if(offCS!=null && numLotto!=null){
                this.testoLotto = (numLotto==1?offCs.Z_ValoreLotto1__c: (numLotto==2?offCs.Z_ValoreLotto2__c: (numLotto==3?offCs.Z_ValoreLotto3__c: null)));
            }

            if(numLotto==0 || numLotto==1) qtaRiga = rigaOff.Z_Quantity__c!=null? rigaOff.Z_Quantity__c: 1;
            else if(numLotto==2) qtaRiga = rigaOff.Z_QuantityLotto2__c!=null? rigaOff.Z_QuantityLotto2__c: 1;
            else if(numLotto==3) qtaRiga = rigaOff.Z_QuantityLotto3__c!=null? rigaOff.Z_QuantityLotto3__c: 1;
            this.qtaLotto = String.valueof(qtaRiga);

        }
    }
    public class negoziazione{
        public String idOpportunity{get;set;}
        public String idOppLineItem{get;set;}
        public String nomeProdotto{get;set;}
        public String codiceProdotto{get;set;}

        public String sconto{get;set;}
        public String quantita{get;set;}
        public String nettoIQ{get;set;}
        public String acquistoGG{get;set;}
    }

}