public class BS_TrattativaStampa {
    public String trattId{get;set;}
    public String trattFase{get;set;}
    public String trattTipo{get;set;}
    public String trattModalita{get;set;}
    public Trattativa__c tratt{get;set;}
    public List<Z_Righe_MDN__c> listRighe{get;set;}
    public List<RigaMDN> listRigheStampa{get;set;}
    public String sDtToday{get {return date.today().format();}}
    public String sDtDal{get;set;}
    public String sDtAl{get;set;}

    public Map<String,String> fasePicklist{get;set;}
    public Map<String,String> tipoPicklist{get;set;}
    public Map<String,String> modalitaPicklist{get;set;}

    public void getFaseList(){
        Schema.DescribeFieldResult fieldResult = Trattativa__c.Fase__c.getDescribe();
        List<Schema.PicklistEntry> values = fieldResult.getPicklistValues();
        fasePicklist = new Map<String,String>();
        for( Schema.PicklistEntry v : values) {
            fasePicklist.put(v.getValue(),v.getLabel());
        }
    }
    public void getTipoList(){
        Schema.DescribeFieldResult fieldResult = Trattativa__c.Tipo_Trattativa__c.getDescribe();
        List<Schema.PicklistEntry> values = fieldResult.getPicklistValues();
        tipoPicklist = new Map<String,String>();
        for( Schema.PicklistEntry v : values) {
            tipoPicklist.put(v.getValue(),v.getLabel());
        }
    }
    public void getModalitaList(){
        Schema.DescribeFieldResult fieldResult = Trattativa__c.Modalita_Recupero__c.getDescribe();
        List<Schema.PicklistEntry> values = fieldResult.getPicklistValues();
        modalitaPicklist = new Map<String,String>();
        for( Schema.PicklistEntry v : values) {
            modalitaPicklist.put(v.getValue(),v.getLabel());
        }
    }
    public BS_TrattativaStampa (){
        trattId = ApexPages.currentPage().getParameters().get('trattId');
        listRighe = new List<Z_Righe_MDN__c>();
        listRigheStampa = new List<RigaMDN>();
        sDtDal='';
        sDtAl='';
        init();
    }
    public void init(){
        getFaseList();
        getTipoList();
        getModalitaList();
        getTrattativa();
        trattFase = fasePicklist.get(tratt.Fase__c);
        trattTipo = tipoPicklist.get(tratt.Tipo_Trattativa__c);
        trattModalita = modalitaPicklist.get(tratt.Modalita_Recupero__c);
        if(tratt.Periodo_Dal__c!=null){sDtDal=tratt.Periodo_Dal__c.format();}
        if(tratt.Periodo_Al__c!=null){sDtAl=tratt.Periodo_Al__c.format();}
        getRigheTrattativa();
    }

    public void getTrattativa(){
        tratt = [
                SELECT /*TUTTI*/Id,Name,Descrizione__c,OwnerId,Owner.Name,Canale__c,
                        Tipo_Trattativa__c,Modalita_Recupero__c,Fase__c,/*Se Sell In*/Cliente__c,Cliente__r.Name,
                        /*SE Sell Out*/GG_Punto_Vendita__c,GG_Punto_Vendita__r.Name,Sede_Invio_MO_NC__c,Sede_Invio_MO_NC__r.Name,Sconto_Merce__c,Valida_Sedi__c,
                        /*TUTTI*/Periodo_Dal__c,Periodo_Al__c, VD__c,Da_cumulare__c/*BICSWITCHON BICSWT-982*/,Famiglia_Articolo__c,
                        /*Roberto 14/5/2021 per BICSWT-1165*/Motivo_del_contributo__c
                FROM Trattativa__c WHERE Id =: trattId
        ];
    }
    public void getRigheTrattativa(){
        listRighe = [
                SELECT Id,Name,Z_Quantit_Target__c,Fatturato_Target__c,Z_Fatt_Target_RR__c,Z_Fatt_Sconto__c,Z_Prodotto__c,Z_Prodotto__r.Name,
                        Z_Prodotto__r.ProductCode,Recupero_Stimato__c,Z_RiordinoGG__c,Z_Sconto_Base__c,Z_Sconto_Extra__c,Z_Sconto__c, Z_Codice_prodotto__c,
                        Z_NettospecGG__c,Z_NettospecMF__c,Z_Prodotto__r.Z_Famiglia_Sconto__c/*BICSWITCHON BICSWT-983*/
                FROM Z_Righe_MDN__c WHERE Trattativa__c =: trattId
        ];

        for(Z_Righe_MDN__c myRiga:listRighe){
            RigaMDN myRigaMDN = new RigaMDN();
            myRigaMDN.nome = myRiga.Name;
            myRigaMDN.productName=myRiga.Z_Prodotto__r.Name;
            myRigaMDN.productCode=myRiga.Z_Prodotto__r.ProductCode;
            myRigaMDN.decQuantita=myRiga.Z_Quantit_Target__c;
            myRigaMDN.decFatturatoTarget=myRiga.Fatturato_Target__c;
            myRigaMDN.decFatturatoTargetRR=myRiga.Z_Fatt_Target_RR__c;
            myRigaMDN.decFatturatoTargetSconto=myRiga.Z_Fatt_Sconto__c;
            myRigaMDN.decRecuperoStimato=myRiga.Recupero_Stimato__c;
            myRigaMDN.decRiordinoGG=myRiga.Z_RiordinoGG__c;
            myRigaMDN.decScontoBase=myRiga.Z_Sconto_Base__c;
            myRigaMDN.decScontoExtra=myRiga.Z_Sconto_Extra__c;
            myRigaMDN.decScontoFinale=myRiga.Z_Sconto__c;
            myRigaMDN.codiceProdotto=myRiga.Z_Codice_prodotto__c;
            myRigaMDN.decNettospecGG=myRiga.Z_NettospecGG__c;
            myRigaMDN.decNettospecCF=myRiga.Z_NettospecMF__c;
            myRigaMDN.famSconto = myRiga.Z_Prodotto__r.Z_Famiglia_Sconto__c;//BICSWITCHON BICSWT-983
            listRigheStampa.add(myRigaMDN);
        }
    }

    public class RigaMDN{
        public String nome{get;set;}
        public String famSconto{get;set;}//BICSWITCHON BICSWT-983
        public String productCode{get;set;}
        public String productName{get;set;}
        public Decimal decQuantita{get; set;}
        public String codiceProdotto{get; set;}
        public String quantita{get{return decQuantita!=null? StringUtilities.formatDecimali(0, (Double)decQuantita):'0';}}

        public Decimal decFatturatoTarget{get;set;}
        public String fatturatoTarget{get{return decFatturatoTarget!=null? StringUtilities.formatDecimali(2, (Double)decFatturatoTarget):'0.00';}}

        public Decimal decFatturatoTargetRR{get;set;}
        public String fatturatoTargetRR{get{return decFatturatoTargetRR!=null? StringUtilities.formatDecimali(2, (Double)decFatturatoTargetRR):'0.00';}}

        public Decimal decFatturatoTargetSconto{get;set;}
        public String fatturatoTargetSconto{get{return decFatturatoTargetSconto!=null? StringUtilities.formatDecimali(2, (Double)decFatturatoTargetSconto):'0.00';}}

        public Decimal decRecuperoStimato{get;set;}
        public String recuperoStimato{get{return decRecuperoStimato!=null? StringUtilities.formatDecimali(2, (Double)decRecuperoStimato):'0.00';}}

        public Decimal decRiordinoGG{get;set;}
        public String riordinoGG{get{return decRiordinoGG!=null? StringUtilities.formatDecimali(2, (Double)(decRiordinoGG)):'0.00';}}

        public Decimal decScontoBase{get;set;}
        public String scontoBase{get{return decScontoBase!=null? StringUtilities.formatDecimali(2, (Double)(decScontoBase)):'0.00';}}

        public Decimal decScontoExtra{get;set;}
        public String scontoExtra{get{return decScontoExtra!=null? StringUtilities.formatDecimali(2, (Double)(decScontoExtra)):'0.00';}}

        public Decimal decScontoFinale{get;set;}
        public String scontoFinale{get{return decScontoFinale!=null? StringUtilities.formatDecimali(2, (Double)(decScontoFinale)):'0.00';}}

        public Decimal decNettospecGG{get;set;}
        public String nettospecGG{get{return decNettospecGG!=null? StringUtilities.formatDecimali(2, (Double)decNettospecGG):'0.00';}}

        public Decimal decNettospecCF{get;set;}
        public String nettospecCF{get{return decNettospecCF!=null? StringUtilities.formatDecimali(2, (Double)decNettospecCF):'0.00';}}
    }

}