@isTest
public class TEST_BS_Stampa {

    @isTest
    public static void testBs_stampa(){
        
        Account acc = [select   id
                        from    Account
                        limit 1];
        
        Opportunity  opp = [select   id, ParametriStampaPrev__c
                            from    Opportunity
                            limit 1];
    
        Offerta__c ofCS =   Offerta__c.getInstance();
        
        List<Z_Offerta__c>  listOff =   [select     id, Name, Z_Stato__c
                                            from    Z_Offerta__c];
        
        List<Z_Gruppo_offerta__c>   listGrp = [select   id, Z_Quantita__c, Z_TotaleFTC__c,Z_TotQMC_PrezzoVendita__c,
                                                        Z_TotaleListino__c, Z_TotQMC_TotaleListino__c, Z_Sconto__c,
                                                        Z_ScontoTotale__c, Z_CostoMontaggio__c, Z_Totale_QMC__c,
                                                        Z_Offerta__r.Z_Stato__c, Z_TotQMC_GGCommerciale__c, Z_TotaleVendita__c,
                                                        Z_TotQMC_PrezzoTrasform__c, Z_TotQMC_ListinoGG__c, Z_QuadroMontatoCablato__c,
                                                        Z_TotQMC_PrezzoTrasfIQ__c, Z_TotQuadri_NettoIQ__c, TotalePrezzoNetto__c,
                                                        TotalePrezzoNettoGG__c, Z_TotNettoIQ__c, Z_TotQuadri_NettoGG__c,Z_ScontoGG__c,
                                                        Z_ScontoTotaleGG__c, TotaleNoPrezzoNetto__c, TotaleNoPrezzoNettoGG__c, Z_TotaleGG__c
                                                from    Z_Gruppo_offerta__c];
    
        List<Z_RigaOfferta__c>   listRigaOff = [select  id, Z_Quantity__c, Z_PrezzoListinoStandard__c,Z_QtaMinAcq__c,
                                                        Z_PrezzoListino__c, Z_PrezzoVendita__c, Z_ScontoTotale__c,
                                                        Z_Offerta__r.Z_Stato__c, Z_ListinoGG__c, Z_PrezzoGG__c, Z_ScontoTotaleGG__c,
                                                        Z_TotaleVendita__c, Z_TotalePrezzoCommerciale__c, Z_PrezzoLotto1__c,
                                                        Z_PrezzoLotto2__c, Z_PrezzoLotto3__c, Z_PrezzoGGLotto1__c, Z_PrezzoGGLotto2__c,
                                                        Z_PrezzoGGLotto3__c, Z_Totale_GG_Commerciale__c, Z_Prezzo_GG_Commerciale__c,
                                                        Z_ScontoCommerciale__c, Z_TotaleListinoNOQMC__c, Z_TotalePrezzoGG__c,
                                                        Z_TotaleListinoGG__c, Z_NonFornibile__c, Prezzo_Netto__c, Prezzo_Netto_IQ__c,
                                                        Prezzo_Netto_GG__c
                                                from    Z_RigaOfferta__c];
    
        List<BS_Opportunity_StampaPreventivo.PreventiviWr> listWr = getListWr(listOff);
        
        Test.startTest();

        BS_Opportunity_StampaPreventivo.saveOppPDF(opp.Id,'parString',acc.Id,'sNegoziazione');
        BS_Opportunity_StampaPreventivo.getFTC();

        BS_Opportunity_StampaPreventivo.getOpportunity(opp.Id);
        BS_Opportunity_StampaPreventivo.updateOpportunity(opp.Id,'testo oggettoofferta');
        BS_Opportunity_StampaPreventivo.getPreventiviWr(opp.Id);

        List<BS_Opportunity_StampaPreventivo.FileWr> selectFiles = BS_Opportunity_StampaPreventivo.selectFile(opp.Id,JSON.serialize(listWr));

        BS_Opportunity_StampaPreventivo.sendEmailClose(opp.Id,'<test@tst.it>','<test@tst.it>', 'Oggetto mail', 'corpo mail',JSON.serialize(selectFiles));


        PageReference pageRef = Page.BS_OpportunityStampa;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('parString',opp.ParametriStampaPrev__c);
        ApexPages.currentPage().getParameters().put('selectedAccountId',acc.Id);
        ApexPages.currentPage().getParameters().put('oppId',opp.Id);
        ApexPages.currentPage().getParameters().put('sNegoziazione','Y');
        ApexPages.currentPage().getParameters().put('sWho','I');
        BS_Stampa stampa1 = new BS_Stampa();

        Bs_Stampa.gruppoPrev newWrap = new Bs_Stampa.gruppoPrev();
        newWrap.grpOff = listGrp[1];
        String myValue = '';
        //myValue = newWrap.sTotalePrezzoGGUnit;
        //myValue = newWrap.sPrezzoNettoFTCUnit;
        //myValue = newWrap.sPrezzoNettoFTC;
        myValue = newWrap.sQta;
        //myValue = newWrap.sTotalePrezzoGG;
        myValue = newWrap.sTotVend;
        //myValue = newWrap.sTotList;
        myValue = newWrap.sTotListQMC;
        myValue = newWrap.sSconto;
        myValue = newWrap.sCostMont;
        myValue = newWrap.sTotQMC;
        myValue = newWrap.sTotaleListinoPrezzoNetto;
        myValue = newWrap.sTotaleListinoPrezzoNettoGG;
        myValue = newWrap.sTotVendQMC;
        myValue = newWrap.sTotList;
        myValue = newWrap.sTotalePrezzoGG;
        myValue = newWrap.sTotalePrezzoGGUnit;
        myValue = newWrap.sPrezzoNettoFTC;
        myValue = newWrap.sPrezzoNettoFTCUnit;
        myValue = newWrap.sTotDeiTotListQMC_GG;
        myValue = newWrap.sTotDeiTotListQMC;
        myValue = newWrap.sTotDeiTotListQMCNPN;
        myValue = newWrap.sTotDeiTotListQMCNPN_GG;
        myValue = newWrap.sCebTotDeiTotVendQMC_GG;
        myValue = newWrap.sCebTotDeiTotVendQMC;
        myValue = newWrap.sTotDeiTotVendQMC_GG;
        myValue = newWrap.sTotDeiTotVendQMC;

        Bs_Stampa.custOfferta newCOWrap = new Bs_Stampa.custOfferta();
        newCOWrap.totList = 100;
        String sTotList = newCOWrap.stotList;
        newCOWrap.totVend = 100;
        String sTotVend = newCOWrap.sTotVend;
        newCOWrap.costoTrasp = 100;
        String costoTraspostoC = newCOWrap.costoTraspostoC;
        newCOWrap.costoImb = 100;
        String costoImballaggioC = newCOWrap.costoImballaggioC;
        String sSconto = newCOWrap.sSconto;
        String sTotPrezzoNetto      = newCOWrap.sTotPrezzoNetto;
        String sTotalePrezzoNetto   = newCOWrap.sTotalePrezzoNetto;
        String sTotaleNoPrezzoNetto = newCOWrap.sTotaleNoPrezzoNetto;
        String sTotDeiTotPrezzi     = newCOWrap.sTotDeiTotPrezzi;

        Bs_Stampa.CustTotOff newCustTotOffWrap = new Bs_Stampa.CustTotOff(listGrp[0]);
        String myNewString = '';
        myNewString = newCustTotOffWrap.sTotVendQMC;
        myNewString = newCustTotOffWrap.sTotVend;
        myNewString = newCustTotOffWrap.sTotListQMC;
        myNewString = newCustTotOffWrap.sPrezzoTrasf;
        myNewString = newCustTotOffWrap.sPrezzoTrasf_GG;
        myNewString = newCustTotOffWrap.sSconto;
        myNewString = newCustTotOffWrap.sCostMont;
        myNewString = newCustTotOffWrap.sTotQMC;
        myNewString = newCustTotOffWrap.sTotListQMC_GG;
        myNewString = newCustTotOffWrap.sTotVendQMC_GG;
        myNewString = newCustTotOffWrap.sScontoGG;
        newCustTotOffWrap.isCliente = true;
        myNewString = newCustTotOffWrap.sRTotaleNoPrezzoNetto;
        myNewString = newCustTotOffWrap.sRTotaleNoPrezzoNettoGG;
        myNewString = newCustTotOffWrap.sRTotalePrezzoNetto;
        myNewString = newCustTotOffWrap.sRTotalePrezzoNettoGG;
        myNewString = newCustTotOffWrap.sRTotalePrezziGG;
        myNewString = newCustTotOffWrap.sRTotalePrezzi;

        Bs_Stampa.custRigaOff newCustRigaOffWrap = new Bs_Stampa.custRigaOff(listRigaOff[1],1,ofCS);
        String myNewCustRigaOffString = '';
        myNewCustRigaOffString = newCustRigaOffWrap.sPrezzoListino;
        myNewCustRigaOffString = newCustRigaOffWrap.sQta;
        myNewCustRigaOffString = newCustRigaOffWrap.sQtaMinAcq;
        myNewCustRigaOffString = newCustRigaOffWrap.sSconto;
        myNewCustRigaOffString = newCustRigaOffWrap.sScontoGG;
        myNewCustRigaOffString = newCustRigaOffWrap.sTotPrezComm;
        myNewCustRigaOffString = newCustRigaOffWrap.sTotPrezCommLotti;
        myNewCustRigaOffString = newCustRigaOffWrap.sPrezComm;
        myNewCustRigaOffString = newCustRigaOffWrap.sPrezCommLotti;
        myNewCustRigaOffString = newCustRigaOffWrap.sTotPrezList;
        myNewCustRigaOffString = newCustRigaOffWrap.sTotPrezGGFinale;
        myNewCustRigaOffString = newCustRigaOffWrap.sPrezGGFinale;
        myNewCustRigaOffString = newCustRigaOffWrap.sPrezGGFinaleLotti;
        myNewCustRigaOffString = newCustRigaOffWrap.sPrezzoListinoGG;
        myNewCustRigaOffString = newCustRigaOffWrap.sTotPrezCommGG;
        myNewCustRigaOffString = newCustRigaOffWrap.sTotPrezListGG;
        myNewCustRigaOffString = newCustRigaOffWrap.sPrezzoListinoTotale;
        myNewCustRigaOffString = newCustRigaOffWrap.sPrezzoListinoTotaleGG;
        myNewCustRigaOffString = newCustRigaOffWrap.sPrezNetto;
        myNewCustRigaOffString = newCustRigaOffWrap.sPrezNettoGG;
    
        Decimal myDec = newCustRigaOffWrap.sPrezzoGGLav;
    
        Boolean myBool = newCustRigaOffWrap.nonForn;
        myBool = newCustRigaOffWrap.bPrezzoNetto;

        Test.stopTest();

    }

    @isTest
    public static void testBS_StampaArticoliSeparati(){
    
        Account acc = [select   id
                        from    Account
                        limit 1];
    
        Opportunity  opp = [select   id, ParametriStampaPrev__c
                            from    Opportunity
                            limit 1];
    
        Offerta__c ofCS =   Offerta__c.getInstance();
    
        List<Z_Offerta__c>  listOff =   [select     id, Name, Z_Stato__c
                                            from    Z_Offerta__c];
    
        List<Z_Gruppo_offerta__c>   listGrp = [select   id, Z_Quantita__c, Z_TotaleFTC__c,Z_TotQMC_PrezzoVendita__c,
                                                        Z_TotaleListino__c, Z_TotQMC_TotaleListino__c, Z_Sconto__c,
                                                        Z_ScontoTotale__c, Z_CostoMontaggio__c, Z_Totale_QMC__c,
                                                        Z_Offerta__r.Z_Stato__c, Z_TotQMC_GGCommerciale__c, Z_TotaleVendita__c,
                                                        Z_TotQMC_PrezzoTrasform__c, Z_TotQMC_ListinoGG__c, Z_QuadroMontatoCablato__c,
                                                        Z_TotQMC_PrezzoTrasfIQ__c, Z_TotQuadri_NettoIQ__c, TotalePrezzoNetto__c,
                                                        TotalePrezzoNettoGG__c, Z_TotNettoIQ__c, Z_TotQuadri_NettoGG__c,Z_ScontoGG__c,
                                                        Z_ScontoTotaleGG__c, TotaleNoPrezzoNetto__c, TotaleNoPrezzoNettoGG__c, Z_TotaleGG__c
                                                from    Z_Gruppo_offerta__c];
    
        List<Z_RigaOfferta__c>   listRigaOff = [select  id, Z_Quantity__c, Z_PrezzoListinoStandard__c,Z_QtaMinAcq__c,
                                                        Z_PrezzoListino__c, Z_PrezzoVendita__c, Z_ScontoTotale__c,
                                                        Z_Offerta__r.Z_Stato__c, Z_ListinoGG__c, Z_PrezzoGG__c, Z_ScontoTotaleGG__c,
                                                        Z_TotaleVendita__c, Z_TotalePrezzoCommerciale__c, Z_PrezzoLotto1__c,
                                                        Z_PrezzoLotto2__c, Z_PrezzoLotto3__c, Z_PrezzoGGLotto1__c, Z_PrezzoGGLotto2__c,
                                                        Z_PrezzoGGLotto3__c, Z_Totale_GG_Commerciale__c, Z_Prezzo_GG_Commerciale__c,
                                                        Z_ScontoCommerciale__c, Z_TotaleListinoNOQMC__c, Z_TotalePrezzoGG__c,
                                                        Z_TotaleListinoGG__c, Z_NonFornibile__c, Prezzo_Netto__c, Prezzo_Netto_IQ__c,
                                                        Prezzo_Netto_GG__c
                                                from    Z_RigaOfferta__c];
    
        List<BS_Opportunity_StampaPreventivo.PreventiviWr> listWr = getListWr(listOff);
    
        Test.startTest();
        
        BS_Opportunity_StampaPreventivo.saveOppPDF(opp.Id,'parString',acc.Id,'sNegoziazione');
        BS_Opportunity_StampaPreventivo.getFTC();

        BS_Opportunity_StampaPreventivo.getOpportunity(opp.Id);
        BS_Opportunity_StampaPreventivo.updateOpportunity(opp.Id,'testo oggettoofferta');
        BS_Opportunity_StampaPreventivo.getPreventiviWr(opp.Id);

        List<BS_Opportunity_StampaPreventivo.FileWr> selectFiles = BS_Opportunity_StampaPreventivo.selectFile(opp.Id,JSON.serialize(listWr));

        BS_Opportunity_StampaPreventivo.sendEmailClose(opp.Id,'<test@tst.it>','<test@tst.it>', 'Oggetto mail', 'corpo mail',JSON.serialize(selectFiles));


        PageReference pageRef = Page.BS_OpportunityStampa;
        Test.setCurrentPage(pageRef);
        
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put('parString',opp.ParametriStampaPrev__c);
        mapParams.put('selectedAccountId',acc.Id);
        mapParams.put('oppId',opp.Id);
        mapParams.put('sNegoziazione','Y');
        mapParams.put('prevId',listOff[0].Id);
        
        BS_Stampa stampa1 = new BS_Stampa();
        
        BS_StampaArticoliSeparati.gruppoPrev newWrap = new BS_StampaArticoliSeparati.gruppoPrev();
        newWrap.grpOff = listGrp[1];
        String myValue = '';
        //myValue = newWrap.sTotalePrezzoGGUnit;
        //myValue = newWrap.sPrezzoNettoFTCUnit;
        //myValue = newWrap.sPrezzoNettoFTC;
        myValue = newWrap.sQta;
        //myValue = newWrap.sTotalePrezzoGG;
        myValue = newWrap.sTotVend;
        //myValue = newWrap.sTotList;
        myValue = newWrap.sTotListQMC;
        myValue = newWrap.sSconto;
        myValue = newWrap.sCostMont;
        myValue = newWrap.sTotQMC;
        myValue = newWrap.sTotaleListinoPrezzoNetto;
        myValue = newWrap.sTotaleListinoPrezzoNettoGG;
        myValue = newWrap.sTotVendQMC;
        myValue = newWrap.sTotList;
        myValue = newWrap.sTotalePrezzoGG;
        myValue = newWrap.sTotalePrezzoGGUnit;
        myValue = newWrap.sPrezzoNettoFTC;
        myValue = newWrap.sPrezzoNettoFTCUnit;
        myValue = newWrap.sTotDeiTotListQMC_GG;
        myValue = newWrap.sTotDeiTotListQMC;
        myValue = newWrap.sTotDeiTotListQMCNPN;
        myValue = newWrap.sTotDeiTotListQMCNPN_GG;
        myValue = newWrap.sCebTotDeiTotVendQMC_GG;
        myValue = newWrap.sCebTotDeiTotVendQMC;
        myValue = newWrap.sTotDeiTotVendQMC_GG;
        myValue = newWrap.sTotDeiTotVendQMC;

        BS_StampaArticoliSeparati.custOfferta newCOWrap = new BS_StampaArticoliSeparati.custOfferta();
        newCOWrap.totList = 100;
        String sTotList = newCOWrap.stotList;
        newCOWrap.totVend = 100;
        String sTotVend = newCOWrap.sTotVend;
        newCOWrap.costoTrasp = 100;
        String costoTraspostoC = newCOWrap.costoTraspostoC;
        newCOWrap.costoImb = 100;
        String costoImballaggioC = newCOWrap.costoImballaggioC;
        String sSconto              = newCOWrap.sSconto;
        String sTotPrezzoNetto      = newCOWrap.sTotPrezzoNetto;
        String sTotalePrezzoNetto   = newCOWrap.sTotalePrezzoNetto;
        String sTotaleNoPrezzoNetto = newCOWrap.sTotaleNoPrezzoNetto;
        String sTotDeiTotPrezzi     = newCOWrap.sTotDeiTotPrezzi;

        BS_StampaArticoliSeparati.CustTotOff newCustTotOffWrap = new BS_StampaArticoliSeparati.CustTotOff(listGrp[0]);
        String myNewString = '';
        myNewString = newCustTotOffWrap.sTotVendQMC;
        myNewString = newCustTotOffWrap.sTotVend;
        myNewString = newCustTotOffWrap.sTotListQMC;
        myNewString = newCustTotOffWrap.sPrezzoTrasf;
        myNewString = newCustTotOffWrap.sPrezzoTrasf_GG;
        myNewString = newCustTotOffWrap.sSconto;
        myNewString = newCustTotOffWrap.sCostMont;
        myNewString = newCustTotOffWrap.sTotQMC;
        myNewString = newCustTotOffWrap.sTotListQMC_GG;
        myNewString = newCustTotOffWrap.sTotVendQMC_GG;
        myNewString = newCustTotOffWrap.sScontoGG;
        myNewString = newCustTotOffWrap.sRTotaleNoPrezzoNetto;
        myNewString = newCustTotOffWrap.sRTotaleNoPrezzoNettoGG;
        myNewString = newCustTotOffWrap.sRTotalePrezzoNetto;
        myNewString = newCustTotOffWrap.sRTotalePrezzoNettoGG;
        myNewString = newCustTotOffWrap.sRTotalePrezziGG;
        myNewString = newCustTotOffWrap.sRTotalePrezzi;

        BS_StampaArticoliSeparati.custRigaOff newCustRigaOffWrap = new BS_StampaArticoliSeparati.custRigaOff(listRigaOff[1],1,ofCS);
        String myNewCustRigaOffString = '';
        myNewCustRigaOffString = newCustRigaOffWrap.sPrezzoListino;
        myNewCustRigaOffString = newCustRigaOffWrap.sQta;
        myNewCustRigaOffString = newCustRigaOffWrap.sQtaMinAcq;
        myNewCustRigaOffString = newCustRigaOffWrap.sSconto;
        myNewCustRigaOffString = newCustRigaOffWrap.sScontoGG;
        myNewCustRigaOffString = newCustRigaOffWrap.sTotPrezComm;
        myNewCustRigaOffString = newCustRigaOffWrap.sTotPrezCommLotti;
        myNewCustRigaOffString = newCustRigaOffWrap.sPrezComm;
        myNewCustRigaOffString = newCustRigaOffWrap.sPrezCommLotti;
        myNewCustRigaOffString = newCustRigaOffWrap.sTotPrezList;
        myNewCustRigaOffString = newCustRigaOffWrap.sTotPrezGGFinale;
        myNewCustRigaOffString = newCustRigaOffWrap.sPrezGGFinale;
        myNewCustRigaOffString = newCustRigaOffWrap.sPrezGGFinaleLotti;
        myNewCustRigaOffString = newCustRigaOffWrap.sPrezzoListinoGG;
        myNewCustRigaOffString = newCustRigaOffWrap.sTotPrezCommGG;
        myNewCustRigaOffString = newCustRigaOffWrap.sTotPrezListGG;
        myNewCustRigaOffString = newCustRigaOffWrap.sPrezzoListinoTotale;
        myNewCustRigaOffString = newCustRigaOffWrap.sPrezzoListinoTotaleGG;
        myNewCustRigaOffString = newCustRigaOffWrap.sPrezNetto;
        myNewCustRigaOffString = newCustRigaOffWrap.sPrezNettoGG;
        
        Decimal myDec = newCustRigaOffWrap.sPrezzoGGLav;
        
        Boolean myBool = newCustRigaOffWrap.nonForn;
        myBool = newCustRigaOffWrap.bPrezzoNetto;
        
        BS_StampaArticoliSeparati constr = new BS_StampaArticoliSeparati();
        Test.stopTest();

    }
    
    @testSetup
    static void generateData(){
    
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
    
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;
    
        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '00182541005';
        acc.Z_Codice_Fiscale__c = '';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'VARESE';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'VARESE';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Macrocategoria__c = 'ST';
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc;

        Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.AccountId=acc.Id;
        opp.DaAssegnare__c=true;
        opp.StageName='Qualifica';
        opp.CloseDate= date.today().addDays(1);
        opp.Stato__c = 'Vendita';
        insert opp;
    
        PRG_RecordTypeID__c prgRT = TestMethod_Data.createPRGRecTypeId();
        insert prgRT;
        
        Product2 prod = new Product2();
        prod.Name='prod1';
        prod.ProductCode = 'xxy';
        prod.Description = 'desc';
        prod.IsActive=true;
        insert prod;
        
        PricebookEntry pbe = [select    id
                                from    PricebookEntry
                                where   Product2Id = :prod.Id and
                                        Pricebook2Id = :Test.getStandardPricebookId()];
    
        OpportunityLineItem oli = new OpportunityLineItem();
        oli.Quantity=1;
        oli.OpportunityId=opp.Id;
        oli.CreatoDaWizard__c=true;
        oli.TotalPrice=100;
        oli.PricebookEntryId=pbe.Id;
        oli.ScontoFinale__c=10;
        oli.NettoIQ__c = 12;
        insert oli;
    
    
        List<Z_Offerta__c> listOff = new List<Z_Offerta__c>();
        Z_Offerta__c off = new Z_Offerta__c();
        off.Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione;
        //off.Z_Stato__c='In Lavorazione';
        off.Name = System.currentTimeMillis()+'-001';
        off.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
        off.Z_Normativa__c='Test';
        off.Z_Listino__c = null;
        off.Z_Preventivista__c  = UserInfo.getUserId();
        off.Opportunity__c = opp.Id;
        listOff.add(off);
    
        Z_Offerta__c off1 = new Z_Offerta__c();
        off1.Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione;
        off1.Name = System.currentTimeMillis()+'-001';
        off1.Z_Tipo__c='Ceb quadri speciali';
        off1.Z_Listino__c = null;
        off1.Z_Preventivista__c  = UserInfo.getUserId();
        off1.Opportunity__c = opp.Id;
        listOff.add(off1);
    
        insert listOff;
    
        List<Z_Gruppo_offerta__c> gruppiList = new List<Z_Gruppo_offerta__c>();
    
        integer i = 0, grpSize = 2;
        Z_Gruppo_offerta__c gruppo;
        
        for(Z_Offerta__c tmpOff: listOff) {
    
            for (integer k = 0; k < grpSize; k++) {
    
                gruppo = createGruppo(tmpOff, i);
                gruppiList.add(gruppo);
            }
            
            i++;
        }
        
        //Z_Gruppo_offerta__c gruppo = createGruppo(off);
        //gruppiList.add(gruppo);
    
        /*Z_Gruppo_offerta__c gruppo1 = createGruppo(off1);
        gruppo1.Name = 'Test1';
        gruppo1.Z_Offerta__c=off1.Id;
        gruppo1.Z_Quantita__c=1;
        gruppiList.add(gruppo1);
    
        Z_Gruppo_offerta__c gruppo2 = new Z_Gruppo_offerta__c();
        gruppo2.Name = 'Test2';
        gruppo2.Z_Offerta__c=off.Id;
        gruppo2.Z_Quantita__c=1;
        gruppiList.add(gruppo2);
        */
        Test.startTest();
        insert gruppiList;
    
        List<Z_RigaOfferta__c> listRighe = new List<Z_RigaOfferta__c>();
        Z_RigaOfferta__c riga;
        
        for(Z_Gruppo_Offerta__c grpOff: gruppiList){
    
            riga = createRigaOff(grpOff, prod);
            listRighe.add(riga);
        }
    
        /*Z_RigaOfferta__c riga1 = new Z_RigaOfferta__c();
        riga1.Z_GruppOfferta__c = gruppo1.Id;
        riga1.Z_Offerta__c=off1.Id;
        riga1.Z_Prodotto__c=prod1.Id;
        riga1.Z_NON_BT_LG__c='No';
        riga1.Z_Quantity__c=2;
        riga1.Z_PrezzoCommerciale__c=10;
        riga1.Z_PrezzoVendita__c=10;
        riga1.Z_MargineMedioGG__c=0.3;
        riga1.Z_QtaMinAcq__c=1;
        riga1.Z_ScontoCommerciale__c=0.3;
        riga1.Z_NonFornibile__c=true;
        riga1.Z_DimA__c=1;
        riga1.Z_DimB__c=1;
        riga1.Z_DimC__c=1;
        riga1.Z_DimU__c=1;
        listRighe.add(riga1);
    
        Z_RigaOfferta__c riga2 = new Z_RigaOfferta__c();
        riga2.Z_GruppOfferta__c = gruppo2.Id;
        riga2.Z_Offerta__c=off.Id;
        riga2.Z_Prodotto__c=prod1.Id;
        riga2.Z_NON_BT_LG__c='No';
        riga2.Z_Quantity__c=2;
        riga2.Z_PrezzoCommerciale__c=10;
        riga2.Z_PrezzoVendita__c=10;
        riga2.Z_MargineMedioGG__c=0.3;
        riga2.Z_QtaMinAcq__c=1;
        riga2.Z_ScontoCommerciale__c=0.3;
        riga2.Z_NonFornibile__c=true;
        riga2.Z_DimA__c=1;
        riga2.Z_DimB__c=1;
        riga2.Z_DimC__c=1;
        riga2.Z_DimU__c=1;
        listRighe.add(riga2);*/

        insert listRighe;
        
        Offerta__c ofCS = new Offerta__c();
        ofCS.Name ='Test';
        ofCS.StatiPDF__c='In Offerta,Elaborata';
        insert ofCS;
    
        List<BS_Opportunity_StampaPreventivo.PreventiviWr> listWr = getListWr(listOff);
    
        String parString = JSON.serialize(listWr);
        Opportunity opp1 = [SELECT Id,ParametriStampaPrev__c FROM Opportunity WHERE Id=:opp.Id];
        opp1.ParametriStampaPrev__c = parString;
        update opp1;
        
        Utility__c ut = new Utility__c();
        ut.Name ='Test';
        ut.Z_OrgWideEmailAddress__c='test@test.it';
        insert ut;
        Test.stopTest();
    }
    
    private static Z_RigaOfferta__c createRigaOff(Z_Gruppo_Offerta__c gruppo, Product2 prod) {
        
        return new Z_RigaOfferta__c(Z_GruppOfferta__c       =   gruppo.Id,
                                    Z_Offerta__c            =   gruppo.Z_Offerta__c,
                                    Z_Prodotto__c           =   prod.Id,
                                    Z_NON_BT_LG__c          =   'No',
                                    Z_Quantity__c           =   2,
                                    Z_PrezzoCommerciale__c  =   10,
                                    Z_PrezzoVendita__c      =   10,
                                    Z_MargineMedioGG__c     =   0.3,
                                    Z_QtaMinAcq__c          =   1,
                                    Z_ScontoCommerciale__c  =   0.3,
                                    Z_NonFornibile__c       =   true,
                                    Z_DimA__c               =   1,
                                    Z_DimB__c               =   1,
                                    Z_DimC__c               =   1,
                                    Z_DimU__c               =   1);
    }
    
    private static Z_Gruppo_offerta__c createGruppo(Z_Offerta__c off, integer num) {
        
        return new Z_Gruppo_offerta__c( Name                        = 'Test'+num,
                                        Z_Offerta__c                = off.Id,
                                        Z_QuadroMontatoCablato__c   = true,
                                        Z_Quantita__c               = 1);

    }
    
    private static List<BS_Opportunity_StampaPreventivo.PreventiviWr> getListWr(List<Z_Offerta__c> listOff) {
        
        List<BS_Opportunity_StampaPreventivo.PreventiviWr> listWr = new List<BS_Opportunity_StampaPreventivo.PreventiviWr>();
        BS_Opportunity_StampaPreventivo.PreventiviWr prWr = new BS_Opportunity_StampaPreventivo.PreventiviWr();
        BS_Opportunity_StampaPreventivo.PreventiviWr prWr1 = new BS_Opportunity_StampaPreventivo.PreventiviWr();
        BS_Opportunity_StampaPreventivo.PreventiviWr prWr2 = new BS_Opportunity_StampaPreventivo.PreventiviWr();
        
        prWr.idPreventivo = listOff[0].Id;
        prWr.nomePreventivo = listOff[0].Name;
        prWr.tipoPreventivo = Cost.RP_SISTEMA_QUADRI;
        prWr.tipoAggregazione = 'Dettagliato';
        prWr.versionePreventivo = '001';
        prWr.bPreventivoIncluso = true;
        prWr.bScontoFinale = true;
        prWr.bQuantitaMinima = true;
        prWr.bQuantita = true;
        prWr.bPrezzoFinale = true;
        prWr.bSommarioQuadri = true;
        prWr.bNonFruibile = true;
        prWr.bListino = true;
        prWr.bTrasformazione = true;
        prWr.bPosizione = true;
        prWr.bWantGestioneLotti = true;
        prWr.bDettaglioArticoli = true;
        prWr.bSommarioQuadri = true;
        prWr.bNote = true;
        prWr.bPrezzoNetto = true;
        prWr.bVisualizzaPrezzoElenco = true;
        prWr.bVisualizzaArticoli = true;
        prWr.bDettaglioArticoliLite = true;
        prWr.bVisualizzaArticoliLite = true;
        
        listWr.add(prWr);
        
        prWr1.idPreventivo = listOff[1].Id;
        prWr1.nomePreventivo = listOff[1].Name;
        prWr1.tipoPreventivo = 'Ceb quadri speciali';
        prWr1.tipoAggregazione = 'Dettagliato';
        prWr1.versionePreventivo = '001';
        prWr1.bPreventivoIncluso = true;
        prWr1.bScontoFinale = true;
        prWr1.bQuantitaMinima = true;
        prWr1.bQuantita = true;
        prWr1.bPrezzoFinale = true;
        prWr1.bNonFruibile = true;
        prWr1.bListino = true;
        prWr1.bTrasformazione = true;
        prWr1.bPosizione = true;
        prWr1.bWantGestioneLotti = true;
        prWr1.bSommarioQuadri = true;
        prWr1.bDettaglioArticoli = true;
        prWr1.bSommarioQuadri = true;
        prWr1.bNote = true;
        prWr1.bPrezzoNetto = true;
        prWr1.bVisualizzaPrezzoElenco = true;
        prWr1.bVisualizzaArticoli = true;
        prWr1.bDettaglioArticoliLite = true;
        prWr1.bVisualizzaArticoliLite = true;
        
        listWr.add(prWr1);
        
        prWr2.idPreventivo = listOff[1].Id;
        prWr2.nomePreventivo = listOff[1].Name;
        prWr2.tipoPreventivo = 'Ceb quadri speciali';
        prWr2.tipoAggregazione = 'Dettagliato';
        prWr2.versionePreventivo = '001';
        prWr2.bPreventivoIncluso = true;
        prWr2.bScontoFinale = true;
        prWr2.bQuantitaMinima = true;
        prWr2.bQuantita = true;
        prWr2.bPrezzoFinale = true;
        prWr2.bNonFruibile = true;
        prWr2.bListino = true;
        prWr2.bTrasformazione = true;
        prWr2.bPosizione = true;
        prWr2.bWantGestioneLotti = false;
        prWr2.bDettaglioArticoli = true;
        prWr2.bSommarioQuadri = true;
        prWr2.bNote = true;
        prWr2.bPrezzoNetto = true;
        prWr2.bVisualizzaPrezzoElenco = true;
        prWr2.bVisualizzaArticoli = true;
        prWr2.bDettaglioArticoliLite = true;
        prWr2.bVisualizzaArticoliLite = true;
        
        listWr.add(prWr2);
        return listWr;
    }
}