public class BS_ScontiVD {

    @AuraEnabled
    public static User getCurrentUser() {
        Id ret = UserInfo.getUserId();
        User retUser = [SELECT Id,Profile.PermissionsModifyAllData,Profile.Name FROM User WHERE Id=:ret];//BICSWT-945 aggiunto il name del Profile
        return retUser;
    }
    @AuraEnabled
    public static Account getAccount(string idAccount) {
        account acc;

        try {
            acc = [select Id, Name, Z_IDCLIENTE__C, Z_DestinazioniVD__c, Z_VD__c, BillingCity, BillingCountry, BillingPostalCode,
                    BillingState, BillingStreet, Owner.Name,OwnerId,Owner.Profile.PermissionsModifyAllData,  (select UserId from AccountTeamMembers) from Account where id = :idAccount];
        } catch (Exception e ) {
            throw new aurahandledException(e.getmessage());

        }
        return acc;
    }

    @AuraEnabled
    public static list <EsicResult> WsSconti(String ZidCliente) {

        //*** DA USARSI SOLO NEI METODI DI TEST ***
        //boolean isTest = false;
        boolean isTest = Test.isRunningTest();
        decimal scTot;
        Integer testCodEsic;
        Integer testDestEsic;
        list<string> testlistFamsco = new list<String>();

        //Separo codice cliente e codice sede
        List<String> listcl = ZidCliente.split('-');

        String CodCli  = listcl[0];
        String CodSede = listcl[1];
        system.debug('H20 CodCli BIC :' + CodCli);
        system.debug('H20 Codice Sede BIC  :' + CodSede);

        WS_CondizioniCliente.CondizioniClientePort ccp = new WS_CondizioniCliente.CondizioniClientePort();
        //Invocazione metodo e stampa risultati con cliente selezionato

        list < WS_CondizioniCliente.outputCondizioniCliente > listScEsic = new List<WS_CondizioniCliente.outputCondizioniCliente>();

        list < EsicResult > returnScEsic = new list < EsicResult >();

        if(!isTest) {
            system.debug('H20 NON TEST');
            listScEsic = ccp.getCondAnagCliente(integer.ValueOf(CodCli), integer.ValueOf(CodSede), null);
            system.debug('listScEsic ' + listScEsic);
        }

        else {
            system.debug('H20 tEST');

            // PARTE ESEGUITA NEI METODI DI TEST
            listScEsic = new List<WS_CondizioniCliente.outputCondizioniCliente>();
            WS_CondizioniCliente.outputCondizioniCliente sconto;

            //for (integer i=0; i < testlistFamsco.size(); i++) {
            sconto = new WS_CondizioniCliente.outputCondizioniCliente();
            sconto.codiceCliente = testCodEsic;
            sconto.codiceSede    = testDestEsic;
            sconto.famigliaSc    = '';//testlistFamsco[i];
            sconto.sc1           = 10;
            sconto.sc2           = 11;
            sconto.sc3           = 12;
            sconto.sc4           = 13;
            sconto.scAm251       = 14;
            sconto.canale    = 'VD';
            listScEsic.Add(sconto);
            //}

        }

        // Se il servizio ritorna una lista vuota devo gestire la segnalazione
        if (listScEsic.isEmpty() ) {
            system.debug('BOBH2O Lista Sconti Esic Vuota');
        }
        else {

            //system.debug('BOBH2O Lista Sconti Esic: ' + listScEsic);

            for ( WS_CondizioniCliente.outputCondizioniCliente occ :listScEsic ) {
                system.debug('H20 Codice CLiente :' + occ.codiceCliente);
                system.debug('H20 Codice Sede :' + occ.codiceSede);
                system.debug('H20 ELEMENTO ESIC :' + occ);
                scTot = 0;

                if( (occ.canale == 'VD' || occ.canale == 'HW') && occ.sc1 > 0 ) {
                    scTot = ( 1 - (( 1 - (occ.sc1/100) ) * ( 1 - (occ.sc2/100) ) * ( 1 - (occ.sc3/100) )))*100;
                    system.debug('Sconto 1 :' + occ.sc1);
                    system.debug('Sconto 2 :' + occ.sc2);
                    system.debug('Sconto 3 :' + occ.sc3);
                    system.debug('Sconto Tot :' + scTot);

                    returnScEsic.add(new EsicResult(occ.codiceCliente,
                            occ.codiceSede,
                            occ.condPagamento,
                            occ.descrPagamento,
                            occ.famigliaSc,
                            occ.sc1,
                            occ.sc2,
                            occ.sc3,
                            occ.sc4,
                            occ.scAm251,
                            occ.canale,
                            ScTot ));
                }
            }
        }

        return returnScEsic;
    }

    public class EsicResult {
        @AuraEnabled public String CodEsic { get; set; }
        @AuraEnabled public Integer CodCli { get; set; }
        @AuraEnabled public Integer codSed { get; set; }
        @AuraEnabled public Integer cdp { get; set; }
        @AuraEnabled public String cdpd { get; set; }
        @AuraEnabled public String fams { get; set; }
        @AuraEnabled public Decimal s1 { get; set; }
        @AuraEnabled public Decimal s2 { get; set; }
        @AuraEnabled public Decimal s3 { get; set; }
        @AuraEnabled public Decimal s4 { get; set; }
        @AuraEnabled public Decimal s25 { get; set; }
        @AuraEnabled public String can { get; set; }
        @AuraEnabled public Decimal scTot { get; set; }

        public EsicResult(Integer codiceCliente, Integer codiceSede, Integer condPagamento, String descrPagamento,
                String famigliaSc, Decimal sc1, Decimal sc2, Decimal sc3, Decimal sc4, Decimal scAm251,
                String canale, Decimal scTot) {

            this.CodEsic = String.valueOf(codiceCliente)  +'/' +  String.valueOf(codiceSede);
            this.CodCli  = codiceCliente;
            this.codSed  = codiceSede;
            this.cdp     = condPagamento;
            this.cdpd    = descrPagamento;
            this.fams    = famigliaSc;
            this.s1      = sc1;
            this.s2      = sc2;
            this.s3      = sc3;
            this.s4      = sc4;
            this.s25     = scAm251;
            this.can     = canale;
            this.scTot   = scTot;

        }
        public EsicResult() {}
    }
    @AuraEnabled
    public static list<EsicResult> getFams(String listEsicJSON,String famToSearch){

        list < EsicResult > returnSearch = new list < EsicResult >();
        list<EsicResult> intialEsicResult = (List<EsicResult>)JSON.deserialize(listEsicJSON,List<EsicResult>.class);

        if (String.IsBlank(famToSearch)) {
            return intialEsicResult;
        }
        famToSearch = famToSearch.toUpperCase();
        for (EsicResult myEsic : intialEsicResult ) {
            String famsString = myEsic.fams;
            if (famsString.contains(famToSearch))
                returnSearch.add(myEsic);
        }

        return returnSearch;
    }

    @AuraEnabled
    public static String getProfiliAbilitati() {
        Utility__c util = Utility__c.getInstance();
        return util.ProfiliAbilitatiScontiVDHW__c;
    }

}