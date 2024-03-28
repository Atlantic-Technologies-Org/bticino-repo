public class PrintPRG {
    //rilascio
    public String            idPRG;
    public Z_Progetto__c     prg {get;set;}
    public String            logoBTPath {get;set;}
    public String            ledStato {get;set;}
    public Account           cliRiferimento {get;set;}
    public User              segnalatoDa {get;set;}
    public String            sospesaFinoA {get;set;}
    public Z_Progetto__c     prgOrig {get;set;}
    public String            numUnit {get;set;}
    public String            garaIE {get;set;}
    public String            aperturaEff {get;set;}
    public String            chiusuraEff {get;set;}
    public String            chiusuraPrev {get;set;}
    public User              uAcdKap {get;set;}
    public String            totaleBO {get;set;}
    public String            totalePotGr {get;set;}
    public String            totalePotIE {get;set;}
    public String            totaleRisBT {get;set;}
    public String            totaleProgPrescr {get;set;}
    public String            mediaTens {get;set;}
    public String            comunicaz {get;set;}
    public String            bassaTens {get;set;}
    public String            btCiv {get;set;}
    public String            edm {get;set;}
    public String            mh {get;set;}
    public String            zucchini {get;set;}
    public String            lighting {get;set;}
    public String            lg2Cablo {get;set;}
    public String            interlink {get;set;}
    public String            lg345 {get;set;}
    public String            btnet {get;set;}
    public String            tvcc {get;set;}
    public String            ups {get;set;}
    public String            testaLetto {get;set;}
    public String            sistChiam {get;set;}
    public String            mediaTensPP {get;set;}
    public String            comunicazPP {get;set;}
    public String            bassaTensPP {get;set;}
    public String            btCivPP {get;set;}
    public String            edmPP {get;set;}
    public String            mhPP {get;set;}
    public String            zucchiniPP {get;set;}
    public String            lightingPP {get;set;}
    public String            lg2CabloPP {get;set;}
    public String            interlinkPP {get;set;}
    public String            lg345PP {get;set;}
    public String            btnetPP {get;set;}
    public String            tvccPP {get;set;}
    public String            upsPP {get;set;}
    public String            testaLettoPP {get;set;}
    public String            sistChiamPP {get;set;}

    public User              uCreatedBy {get;set;}
    public User              uLastModify {get;set;}
    public User              uTitolare {get;set;}

    public Boolean           pContrTA {get;set;}
    public Boolean           pVL {get;set;}
    public Boolean           BaseOff {get;set;}
    public Boolean           PrevFatt {get;set;}
    public Boolean           Ris {get;set;}
    public Boolean           Prev {get;set;}
    public Boolean           isNote {get;set;}

    public List<ClientiCoinvolti>  clCoinv {get;set;}
    List<Z_Clienti_Coinvolti__c> ccList = new List<Z_Clienti_Coinvolti__c>();
    public List<TeamAzione>  teamAz {get;set;}
    List<Z_Team_Azione__c> taList = new List<Z_Team_Azione__c>();
//    public List<ContributiTeamAzione> cta {get;set;}
    //List<Z_Contributi_Team_Azione__c> ctaList = new List<Z_Contributi_Team_Azione__c>();  /*Dario Buitta 2023-09-19 Pulizia
//    public List<VendorList> vl {get;set;}
   // List<Z_Vendor_List__c> vlList = new List<Z_Vendor_List__c>(); /*Dario Buitta 2023-09-19 Pulizia
//    public List<BaseOfferta> bo {get;set;}
    List<Z_Base_Offerta__c> boList = new List<Z_Base_Offerta__c>();
//    public List<PrevisioniDiFatturato> pf {get;set;}
    //List<Z_Progetto_Previsione__c> pfList = new List<Z_Progetto_Previsione__c>(); /*Dario Buitta 2023-09-19 Pulizia
//    public List<Risultati> risul {get;set;}
   // List<Z_Risultati__c> risulList = new List<Z_Risultati__c>();  /*Dario Buitta 2023-09-19 Pulizia
//    public List<Preventivo> preventivo {get;set;}
    //List<Z_Progetto_Preventivo__c> preventivoList = new List<Z_Progetto_Preventivo__c>(); /*Dario Buitta 2023-09-19 Pulizia

    public List<NotePrg> notePrg {get;set;}
    public List<NotePrg> allegatiPrg {get;set;}


    //20190102 BICSWITCH - ftrapani modifica per recupero nuove note e nuove related
    //List<Note> notePrgList = new List<Note>();
    //List<Attachment> allegatiPrgList = new List<Attachment >();
    public Boolean           isPotenziali {get;set;}
    public Boolean           isPreventivi {get;set;}
    public String            dataGaraST {get;set;}
    public String            potPrescrittoRR {get;set;}
    public String            baseNegoziata {get;set;}
    public String            venduto {get;set;}
    public String            potBTsum {get;set;}
    public String            faseProgetto {get;set;}

    List<Z_Progetto__c> progList = new List<Z_Progetto__c>();
    List<Potenziale__c> potenzialiList = new List<Potenziale__c>();
    public List<PotenzialeWrapper> potenzialiPrg {get;set;}



    public PrintPRG (ApexPages.StandardController ctrl) {

        pContrTA = false;
        pVL = false;
        BaseOff = false;
        PrevFatt = false;
        Ris = false;
        Prev = false;
        isNote = false;
        isPotenziali = false;
        isPreventivi = false;

        if(apexpages.currentpage().getparameters().get('pContrTA') != null)    pContrTA = Boolean.valueOf(apexpages.currentpage().getparameters().get('pContrTA'));
        if(apexpages.currentpage().getparameters().get('pVL') != null)    pVL = Boolean.valueOf(apexpages.currentpage().getparameters().get('pVL'));
        if(apexpages.currentpage().getparameters().get('BaseOff') != null)    BaseOff = Boolean.valueOf(apexpages.currentpage().getparameters().get('BaseOff'));
        if(apexpages.currentpage().getparameters().get('PrevFatt') != null)    PrevFatt = Boolean.valueOf(apexpages.currentpage().getparameters().get('PrevFatt'));
        if(apexpages.currentpage().getparameters().get('Ris') != null)    Ris = Boolean.valueOf(apexpages.currentpage().getparameters().get('Ris'));
        if(apexpages.currentpage().getparameters().get('Prev') != null)    Prev = Boolean.valueOf(apexpages.currentpage().getparameters().get('Prev'));
        if(apexpages.currentpage().getparameters().get('Note') != null)    isNote = Boolean.valueOf(apexpages.currentpage().getparameters().get('Note'));
        if(apexpages.currentpage().getparameters().get('potenziali') != null)    isPotenziali = Boolean.valueOf(apexpages.currentpage().getparameters().get('potenziali'));
        if(apexpages.currentpage().getparameters().get('preventivi') != null)    isPreventivi = Boolean.valueOf(apexpages.currentpage().getparameters().get('preventivi'));

        idPRG = apexpages.currentpage().getparameters().get('idPRG');
        prg = [select Id, Name, OwnerId, CreatedById, LastModifiedById, Z_Stato_dell_Opportunit__c, Z_Led_Stato__c, Z_Completamento_Lavoro__c, Z_Mercato__c,
               Z_Settore_di_Mercato__c, Z_ID_Opportunit__c, Z_Categoria_Lavoro__c, Z_Tipo_di_Opportunita__c, Z_Fonte_Opportunita__c,
               Z_Account__c, Z_Nome_Bando__c, Z_ID_Cliente__c, Z_Segnalato_da__c, Z_Citt_Cliente__c, Z_Sospesa_Fino_a__c,
               Z_Progetto_Originale__c, Z_Provincia_Cliente__c, Z_Region_Cliente__c, Z_Accordo_S_Tecnico__c, Z_Tipo_Lavoro__c, Z_Indirizzo__c,
               Z_Numero_Unit__c, Z_citta__c, Z_CAP__c, Z_Provincia__c, Z_AreaCompetenza__c,
               Z_Nazione__c, Z_Gara_IE__c,
               Z_Apertura_Effettiva_del_Progetto__c, Z_Chiusura_Effettiva__c, Z_Chiusura_Prevista_Progetto__c, Z_Potenziale_IE__c, Z_Totale_Base_Offerta__c,
               Z_Totale_Potenziale_Gruppo__c, Z_Totale_Risultati__c, Z_Totale_Progettato_Prescitto__c, Z_Media_Tensione_Pot_Lav__c, Z_Comunicazione__c,
               Z_Bassa_Tensione_Pot_Lav__c, Z_Bticino_Civile__c, Z_EDM__c, Z_MH__c, Z_Zucchini__c, Z_LIGHTING_Pot_Lav__c, Z_LG2_Cablofil_Pot_Lav__c,
               Z_INTERLINK_Pot_Lav__c, Z_LG3_LG4_LG5_Pot_Lav__c, Z_BTNET__c, Z_TVCC_Pot_Lav__c, Z_UPS_Pot_Lav__c, Z_Media_Tensione_Prog_Pres__c,
               Z_Comunicazione_Prog_Pres__c, Z_Bassa_Tensione_Prog_Pres__c, Z_BT_LG_Civile_Prog_Pres__c, Z_EDM_Prog_Pres__c, Z_My_Home_Prog_Pres__c,
               Z_Zucchini_Prog_Pres__c, Z_Lighting_Prog_Pres__c, Z_LG2_Cablofil_Prog_Pres__c, Z_Interlink_Prog_Pres__c, Z_LG3_LG4_LG5_Prog_Pres__c,
               Z_BTNET_Prog_Pres__c, Z_TVCC_Prog_Pres__c, Z_UPS_Prog_Pres__c, Z_Progetto_orig__c, Z_Stadio_Bando__c, Z_ACD_KAP__c, Z_Anno_di_competenza__c,
               Z_Testaletto_Pot_Lav__c, Z_Testaletto_Prog_Pres__c, Z_Sistema_di_chiamata_Pot_Lav__c, Z_Sistema_di_chiamata_Prog_Pres__c,
               StudioTecnico__r.Name, DataGaraST__c, Trimestre_primo_ordine__c, TrimestreUltimoOrdine__c, Potenziale_Prescritto_RR__c, Base_Negoziata__c, Venduto__c, PotenzialeBticino_SUM__c,
               (SELECT Id FROM AttachedContentNotes), //20190102 BICSWITCH - ftrapani - nuove note
               (SELECT ContentDocumentId FROM AttachedContentDocuments), //20190102 BICSWITCH - ftrapani - nuovi files
               (SELECT Famiglia__c, PotenzialeFTC__c, PrescrittoRR__c, BaseNegoziata__c, Stato__c, Venduto__c FROM Potenziali__r) //20190102 BICSWITCH - ftrapani - potenziali
               from Z_Progetto__c where Id = :idPRG];

        // Inserisco il LOGO BT
        PDFImages__c imgCustSett = PDFImages__c.getInstance();
        logoBTPath=imgCustSett.logoBT__c;

        // Inserisco il Led di Stato
        /*if(prg.Z_Stato_dell_Opportunit__c == Cost.PROGETTO_STATO_IN_PROGETTAZIONE) ledStato=imgCustSett.PRG_In_Progettazione__c;
        if(prg.Z_Stato_dell_Opportunit__c == Cost.PROGETTO_STATO_IN_GARA) ledStato=imgCustSett.PRG_In_Gara__c;
        if(prg.Z_Stato_dell_Opportunit__c == Cost.PROGETTO_STATO_AGGIUDICATA) ledStato=imgCustSett.PRG_Aggiudicata__c;
        if(prg.Z_Stato_dell_Opportunit__c == Cost.PROGETTO_STATO_ESECUZIONE) ledStato=imgCustSett.PRG_Esecuzione__c;
        if(prg.Z_Stato_dell_Opportunit__c == Cost.PROGETTO_STATO_SOSPESA) ledStato=imgCustSett.PRG_Sospesa__c;
        if(prg.Z_Stato_dell_Opportunit__c == Cost.PROGETTO_STATO_BANDO) ledStato=imgCustSett.PRG_Bando__c;
        if(prg.Z_Stato_dell_Opportunit__c == Cost.PROGETTO_STATO_CHIUSO) {
            if(prg.Z_Completamento_Lavoro__c == 'Tutto OK') ledStato=imgCustSett.PRG_Chiusa_OK__c;
            if(prg.Z_Completamento_Lavoro__c == 'Tutto KO') ledStato=imgCustSett.PRG_Chiusa_KO__c;
            if(prg.Z_Completamento_Lavoro__c == 'Parziale') ledStato=imgCustSett.PRG_Chiusa_Parziale__c;
        }*/
        ledStato = prg.Z_Stato_dell_Opportunit__c;
        if(prg.Z_Stato_dell_Opportunit__c == Cost.PROGETTO_STATO_CHIUSO) {
            ledStato = prg.Z_Completamento_Lavoro__c;
        }


        Schema.DescribeFieldResult fieldResultP = Z_Progetto__c.Z_Stato_dell_Opportunit__c.getDescribe();
        List<Schema.PicklistEntry> valuesP = fieldResultP.getPicklistValues();
        Map<String,String> MapValueLabelP = new Map<String,String>();
        for( Schema.PicklistEntry v : valuesP) {
            MapValueLabelP.put(v.getValue(),v.getLabel());
        }
        faseProgetto =  String.isNotBlank(prg.Z_Stato_dell_Opportunit__c)?MapValueLabelP.get(prg.Z_Stato_dell_Opportunit__c):'';

        // Recupero i campi speciali

        if(prg.Potenziale_Prescritto_RR__c != null)    potPrescrittoRR = StringUtilities.formatDecimali(double.ValueOf(prg.Potenziale_Prescritto_RR__c));
        if(prg.Base_Negoziata__c != null)    baseNegoziata = StringUtilities.formatDecimali(double.ValueOf(prg.Base_Negoziata__c));
        if(prg.Venduto__c != null)    venduto = StringUtilities.formatDecimali(double.ValueOf(prg.Venduto__c));

        if(prg.Z_Account__c != null)    cliRiferimento=[Select Id, Name from Account where Id = :prg.Z_Account__c];
        if(prg.Z_Segnalato_da__c != null)    segnalatoDa=[Select Id, Name from User where Id = :prg.Z_Segnalato_da__c];
        if(prg.Z_Sospesa_Fino_a__c != null)    sospesaFinoA = DateTime.newInstance(prg.Z_Sospesa_Fino_a__c.year(), prg.Z_Sospesa_Fino_a__c.month(), prg.Z_Sospesa_Fino_a__c.day()).format('dd/MM/yyyy');
        if(prg.Z_Progetto_Originale__c != null)    prgOrig=[Select Id, Name from Z_Progetto__c where Id = :prg.Z_Progetto_Originale__c];
        if(prg.Z_Numero_Unit__c != null)    numUnit = String.valueOf((prg.Z_Numero_Unit__c).longValue());

        if(prg.DataGaraST__c != null)    dataGaraST = DateTime.newInstance(prg.DataGaraST__c.year(), prg.DataGaraST__c.month(), prg.DataGaraST__c.day()).format('dd/MM/yyyy');
        if(prg.Z_Gara_IE__c != null)    garaIE = DateTime.newInstance(prg.Z_Gara_IE__c.year(), prg.Z_Gara_IE__c.month(), prg.Z_Gara_IE__c.day()).format('dd/MM/yyyy');
        if(prg.Z_Apertura_Effettiva_del_Progetto__c != null)    aperturaEff = DateTime.newInstance(prg.Z_Apertura_Effettiva_del_Progetto__c.year(), prg.Z_Apertura_Effettiva_del_Progetto__c.month(), prg.Z_Apertura_Effettiva_del_Progetto__c.day()).format('dd/MM/yyyy');
        if(prg.Z_Chiusura_Effettiva__c != null)    chiusuraEff = DateTime.newInstance(prg.Z_Chiusura_Effettiva__c.year(), prg.Z_Chiusura_Effettiva__c.month(), prg.Z_Chiusura_Effettiva__c.day()).format('dd/MM/yyyy');
        if(prg.Z_Chiusura_Prevista_Progetto__c != null)    chiusuraPrev = DateTime.newInstance(prg.Z_Chiusura_Prevista_Progetto__c.year(), prg.Z_Chiusura_Prevista_Progetto__c.month(), prg.Z_Chiusura_Prevista_Progetto__c.day()).format('dd/MM/yyyy');

        if(prg.Z_ACD_KAP__c != null)    uAcdKap = [Select Id, Name from User where Id = :prg.Z_ACD_KAP__c];

        if(prg.PotenzialeBticino_SUM__c != null)    potBTsum = StringUtilities.formatDecimali(double.ValueOf(prg.PotenzialeBticino_SUM__c));

        if(prg.Z_Potenziale_IE__c != null)    totalePotIE = StringUtilities.formatDecimali(double.ValueOf(prg.Z_Potenziale_IE__c));
        if(prg.Z_Totale_Potenziale_Gruppo__c != null)    totalePotGr = StringUtilities.formatDecimali(double.ValueOf(prg.Z_Totale_Potenziale_Gruppo__c));
        if(prg.Z_Totale_Base_Offerta__c != null)    totaleBO = StringUtilities.formatDecimali(double.ValueOf(prg.Z_Totale_Base_Offerta__c));
        if(prg.Z_Totale_Risultati__c != null)    totaleRisBT = StringUtilities.formatDecimali(double.ValueOf(prg.Z_Totale_Risultati__c));
        if(prg.Z_Totale_Progettato_Prescitto__c != null)    totaleProgPrescr = StringUtilities.formatDecimali(double.ValueOf(prg.Z_Totale_Progettato_Prescitto__c));

        if(prg.Z_Media_Tensione_Pot_Lav__c != null)    mediaTens = StringUtilities.formatDecimali(double.ValueOf(prg.Z_Media_Tensione_Pot_Lav__c));
        if(prg.Z_Comunicazione__c != null)    comunicaz = StringUtilities.formatDecimali(double.ValueOf(prg.Z_Comunicazione__c));
        if(prg.Z_Bassa_Tensione_Pot_Lav__c != null)    bassaTens = StringUtilities.formatDecimali(double.ValueOf(prg.Z_Bassa_Tensione_Pot_Lav__c));
        if(prg.Z_Bticino_Civile__c != null)    btCiv = StringUtilities.formatDecimali(double.ValueOf(prg.Z_Bticino_Civile__c));
        if(prg.Z_EDM__c != null)    edm = StringUtilities.formatDecimali(double.ValueOf(prg.Z_EDM__c));
        if(prg.Z_MH__c != null)    mh = StringUtilities.formatDecimali(double.ValueOf(prg.Z_MH__c));
        if(prg.Z_Zucchini__c != null)    zucchini = StringUtilities.formatDecimali(double.ValueOf(prg.Z_Zucchini__c));
        if(prg.Z_LIGHTING_Pot_Lav__c != null)    lighting = StringUtilities.formatDecimali(double.ValueOf(prg.Z_LIGHTING_Pot_Lav__c));
        if(prg.Z_LG2_Cablofil_Pot_Lav__c != null)    lg2Cablo = StringUtilities.formatDecimali(double.ValueOf(prg.Z_LG2_Cablofil_Pot_Lav__c));
        if(prg.Z_INTERLINK_Pot_Lav__c != null)    interlink = StringUtilities.formatDecimali(double.ValueOf(prg.Z_INTERLINK_Pot_Lav__c));
        if(prg.Z_LG3_LG4_LG5_Pot_Lav__c != null)    lg345 = StringUtilities.formatDecimali(double.ValueOf(prg.Z_LG3_LG4_LG5_Pot_Lav__c));
        if(prg.Z_BTNET__c != null)    btnet = StringUtilities.formatDecimali(double.ValueOf(prg.Z_BTNET__c));
        if(prg.Z_TVCC_Pot_Lav__c != null)    tvcc = StringUtilities.formatDecimali(double.ValueOf(prg.Z_TVCC_Pot_Lav__c));
        if(prg.Z_UPS_Pot_Lav__c != null)    ups = StringUtilities.formatDecimali(double.ValueOf(prg.Z_UPS_Pot_Lav__c));
        if(prg.Z_Testaletto_Pot_Lav__c != null)    testaLetto = StringUtilities.formatDecimali(double.ValueOf(prg.Z_Testaletto_Pot_Lav__c));
        if(prg.Z_Sistema_di_chiamata_Pot_Lav__c != null)    sistChiam = StringUtilities.formatDecimali(double.ValueOf(prg.Z_Sistema_di_chiamata_Pot_Lav__c));

        if(prg.Z_Media_Tensione_Prog_Pres__c != null)    mediaTensPP = StringUtilities.formatDecimali(double.ValueOf(prg.Z_Media_Tensione_Prog_Pres__c));
        if(prg.Z_Comunicazione_Prog_Pres__c != null)    comunicazPP = StringUtilities.formatDecimali(double.ValueOf(prg.Z_Comunicazione_Prog_Pres__c));
        if(prg.Z_Bassa_Tensione_Prog_Pres__c != null)    bassaTensPP = StringUtilities.formatDecimali(double.ValueOf(prg.Z_Bassa_Tensione_Prog_Pres__c));
        if(prg.Z_BT_LG_Civile_Prog_Pres__c != null)    btCivPP = StringUtilities.formatDecimali(double.ValueOf(prg.Z_BT_LG_Civile_Prog_Pres__c));
        if(prg.Z_EDM_Prog_Pres__c != null)    edmPP = StringUtilities.formatDecimali(double.ValueOf(prg.Z_EDM_Prog_Pres__c));
        if(prg.Z_My_Home_Prog_Pres__c != null)    mhPP = StringUtilities.formatDecimali(double.ValueOf(prg.Z_My_Home_Prog_Pres__c));
        if(prg.Z_Zucchini_Prog_Pres__c != null)    zucchiniPP = StringUtilities.formatDecimali(double.ValueOf(prg.Z_Zucchini_Prog_Pres__c));
        if(prg.Z_Lighting_Prog_Pres__c != null)    lightingPP = StringUtilities.formatDecimali(double.ValueOf(prg.Z_Lighting_Prog_Pres__c));
        if(prg.Z_LG2_Cablofil_Prog_Pres__c != null)    lg2CabloPP = StringUtilities.formatDecimali(double.ValueOf(prg.Z_LG2_Cablofil_Prog_Pres__c));
        if(prg.Z_Interlink_Prog_Pres__c != null)    interlinkPP = StringUtilities.formatDecimali(double.ValueOf(prg.Z_Interlink_Prog_Pres__c));
        if(prg.Z_LG3_LG4_LG5_Prog_Pres__c != null)    lg345PP = StringUtilities.formatDecimali(double.ValueOf(prg.Z_LG3_LG4_LG5_Prog_Pres__c));
        if(prg.Z_BTNET_Prog_Pres__c != null)    btnetPP = StringUtilities.formatDecimali(double.ValueOf(prg.Z_BTNET_Prog_Pres__c));
        if(prg.Z_TVCC_Prog_Pres__c != null)    tvccPP = StringUtilities.formatDecimali(double.ValueOf(prg.Z_TVCC_Prog_Pres__c));
        if(prg.Z_UPS_Prog_Pres__c != null)    upsPP = StringUtilities.formatDecimali(double.ValueOf(prg.Z_UPS_Prog_Pres__c));
        if(prg.Z_Testaletto_Prog_Pres__c != null)    testaLettoPP = StringUtilities.formatDecimali(double.ValueOf(prg.Z_Testaletto_Prog_Pres__c));
        if(prg.Z_Sistema_di_chiamata_Prog_Pres__c != null)    sistChiamPP = StringUtilities.formatDecimali(double.ValueOf(prg.Z_Sistema_di_chiamata_Prog_Pres__c));

        if(prg.CreatedById != null)    uCreatedBy=[Select Id, Name from User where Id = :prg.CreatedById];
        if(prg.LastModifiedById != null)    uLastModify=[Select Id, Name from User where Id = :prg.LastModifiedById];
        if(prg.OwnerId!= null)    uTitolare=[Select Id, Name from User where Id = :prg.OwnerId];

        // Recupero i Clienti Coinvolti
        clCoinv = new List<ClientiCoinvolti>();
        // Roberto 07/04/2017 tolto campo Z_Referente__c ,  Z_Mansione_Contatto__c
        // Per dismissione dei due campi
        ccList = [select Z_Led__c, Z_Account__c, Z_Utente__c, Z_Ruolo_Cliente__c, Z_Region__c
                  from Z_Clienti_Coinvolti__c where Z_Progetto__c = :prg.Id and isDeleted = false];
        for(Z_Clienti_Coinvolti__c cc : ccList)
        {
            Boolean           visLed;
            String            ledIQAgg;
            String            nomeClCoinv;
            String            vendAss;
            // Roberto 07/04/2017 per dismissione campo referente
            //String            referente;
            if(cc.Z_Ruolo_Cliente__c == Cost.RUOLO_CLIENTE_IQ_AGGIUDICATARIO) {
                visLed = true;
                ledIQAgg=imgCustSett.Led_IQ_Aggiudicatario__c;
            } else {
                visLed = false;
                ledIQAgg = null;
            }

            if(cc.Z_Account__c != null)    nomeClCoinv = [select Name from Account where Id = :cc.Z_Account__c].Name;
            if(cc.Z_Utente__c != null)    vendAss = [select Name from User where Id = :cc.Z_Utente__c].Name;
            // Roberto 07/04/2017 per dismissione campo referente
            //if(cc.Z_Referente__c != null)    referente = [select Name from Contact where Id = :cc.Z_Referente__c].Name;
            // Roberto 07/04/2017 per dismissione campo referente
            //clCoinv.add(new ClientiCoinvolti(visLed,ledIQAgg,nomeClCoinv,vendAss,cc.Z_Ruolo_Cliente__c,cc.Z_Region__c,referente,cc.Z_Mansione_Contatto__c));
            clCoinv.add(new ClientiCoinvolti(visLed,ledIQAgg,nomeClCoinv,vendAss,cc.Z_Ruolo_Cliente__c,cc.Z_Region__c));
        }


        // Recupero il Team Azione
        teamAz = new List<TeamAzione>();
        taList = [select ID_Venditore_Associato_2__c, Name, Z_Azione__c, Z_Ruolo_Venditore__c, Z_Scadenza__c, Z_Utente__c
                  from Z_Team_Azione__c where Z_Progetto__c = :prg.Id and isDeleted = false];
        for(Z_Team_Azione__c ta : taList)
        {
            String            vendAss;
            String            dtScadenza;

            if(ta.Z_Utente__c != null)    vendAss = [select Name from User where Id = :ta.Z_Utente__c].Name;
            if(ta.Z_Scadenza__c != null)    dtScadenza = DateTime.newInstance(ta.Z_Scadenza__c.year(), ta.Z_Scadenza__c.month(), ta.Z_Scadenza__c.day()).format('dd/MM/yyyy');

            teamAz.add(new TeamAzione(ta.Z_Azione__c,vendAss,ta.ID_Venditore_Associato_2__c,ta.Z_Ruolo_Venditore__c,dtScadenza,ta.Name));
        }

        // *** Aggiungo gli elenchi correlati selezionabili in aggiunta alla Stampa Base ***
/*
        // Recupero i Contributi del Team Azione
//        cta = new List<ContributiTeamAzione>();
        ctaList = [Select CreatedById, LastModifiedDate, Name, Z_Descrizione_estesa_contributo__c, Z_Descrizione_sintetica_contributo__c, Z_Progetto__c, Z_Presenza_Allegati__c
                from Z_Contributi_Team_Azione__c where Z_Progetto__c=:prg.Id and isDeleted = false];
        for(Z_Contributi_Team_Azione__c c : ctaList)
        {
            String            creatoDa;
            String            dtLastMod;

            if(c.CreatedById != null)    creatoDa = [select Name from User where Id = :c.CreatedById].Name;
            if(c.LastModifiedDate != null)    dtLastMod = DateTime.newInstance(c.LastModifiedDate.year(), c.LastModifiedDate.month(), c.LastModifiedDate.day()).format('dd/MM/yyyy');

//            cta.add(new ContributiTeamAzione(c.Name,c.Z_Descrizione_sintetica_contributo__c,c.Z_Descrizione_estesa_contributo__c,creatoDa,dtLastMod,c.Z_Presenza_Allegati__c));
        }
*/
/*
        // Recupero la Vendor List
//        vl = new List<VendorList>();
        vlList = [Select Name, Z_Capitolato_Bticino__c, Z_Concorrente__c, Z_Concorrente_2__c, Z_Concorrente_3__c, Z_Potenziale_Lavoro__c,
               Z_Presenza_Schema_Elettrico__c, Z_Progettazione_KAP__c, Z_Progetto__c from Z_Vendor_List__c
               where Z_Progetto__c=:prg.Id and isDeleted = false];

        for(Z_Vendor_List__c v : vlList)
        {
            String            cnc1;
            String            cnc2;
            String            cnc3;

            if(v.Z_Concorrente__c != null)    cnc1 = [Select Id, Name, Z_Descrizione__c from Z_Concorrente_tab__c where Id = :v.Z_Concorrente__c].Name;
            if(v.Z_Concorrente_2__c != null)    cnc2 = [Select Id, Name, Z_Descrizione__c from Z_Concorrente_tab__c where Id = :v.Z_Concorrente_2__c].Name;
            if(v.Z_Concorrente_3__c != null)    cnc3 = [Select Id, Name, Z_Descrizione__c from Z_Concorrente_tab__c where Id = :v.Z_Concorrente_3__c].Name;

//            vl.add(new VendorList(v.Z_Potenziale_Lavoro__c,cnc1,cnc2,cnc3,v.Z_Capitolato_Bticino__c,v.Z_Progettazione_KAP__c));
        }
*/
/*
        // Recupero la Base Offerta
//        bo = new List<BaseOfferta>();
        boList = [Select Inserito_da__c, Name, Z_Codice_Preventivo__c, Z_Macrofamiglia__c, Z_Prodotto__c, Z_Progetto__c, Z_Valore_Potenziale__c
                  from Z_Base_Offerta__c z where Z_Progetto__c=:prg.Id and isDeleted = false];

        for(Z_Base_Offerta__c bOff : boList)
        {
            String        squadra;
            String        valPotenz;

            if(bOff.Z_Prodotto__c != null)    squadra = [Select Id, Name, Z_Squadra__c from Product2 where Id = :bOff.Z_Prodotto__c].Name;
            if(bOff.Z_Valore_Potenziale__c != null)    valPotenz = StringUtilities.formatDecimali(double.ValueOf(bOff.Z_Valore_Potenziale__c));

//            bo.add(new BaseOfferta(bOff.Z_Macrofamiglia__c,squadra,valPotenz,bOff.Z_Codice_Preventivo__c,bOff.Inserito_da__c));
        }
*/
/*
        // Recupero le Previsioni di Fatturato
//        pf = new List<PrevisioniDiFatturato>();
        pfList = [Select Inserito_da__c, Name, Z_Anno_Prev__c, Z_Codice_Preventivo__c, Z_Macrofamiglia__c, Z_Prodotto__c, Z_Progetto__c,
                  Z_Trimestre__c, Z_Valore_Potenziale__c from Z_Progetto_Previsione__c
                  where Z_Progetto__c=:prg.Id and isDeleted = false];

        for(Z_Progetto_Previsione__c prFatt : pfList)
        {
            String        squadra;
            String        valPotenz;

            if(prFatt.Z_Prodotto__c != null)    squadra = [Select Id, Name, Z_Squadra__c from Product2 where Id = :prFatt.Z_Prodotto__c].Name;
            if(prFatt.Z_Valore_Potenziale__c != null)    valPotenz = StringUtilities.formatDecimali(double.ValueOf(prFatt.Z_Valore_Potenziale__c));

//            pf.add(new PrevisioniDiFatturato(prFatt.Z_Macrofamiglia__c,squadra,prFatt.Z_Anno_Prev__c,prFatt.Z_Trimestre__c,valPotenz,prFatt.Z_Codice_Preventivo__c,prFatt.Inserito_da__c));
        }
*/
/*
        // Recupero i Risultati
//        risul = new List<Risultati>();
        risulList = [Select Inserito_da__c, Name, Z_Concorrente__c, Z_Data_di_Inserimento__c, Z_Fatturato_Effettivo__c, Z_Fatturato_Target__c,
                     Z_Progetto__c, Z_SquadraID__c, Z_ID_Trattativa__c from Z_Risultati__c where Z_Progetto__c=:prg.Id and isDeleted = false];

        for(Z_Risultati__c ri: risulList)
        {
            String        dtInserim;
            String        squadra;
            String        fattEffettivo;
            String        fattTarget;
            String        acquisitoDa;

            if(ri.Z_Data_di_Inserimento__c != null)    dtInserim = DateTime.newInstance(ri.Z_Data_di_Inserimento__c.year(), ri.Z_Data_di_Inserimento__c.month(), ri.Z_Data_di_Inserimento__c.day()).format('dd/MM/yyyy');
            if(ri.Z_SquadraID__c != null)    squadra = [Select Id, Name, Z_Squadra__c from Product2 where Id = :ri.Z_SquadraID__c].Name;
            if(ri.Z_Fatturato_Effettivo__c != null)    fattEffettivo = StringUtilities.formatDecimali(double.ValueOf(ri.Z_Fatturato_Effettivo__c));
            if(ri.Z_Fatturato_Target__c != null)    fattTarget = StringUtilities.formatDecimali(double.ValueOf(ri.Z_Fatturato_Target__c));
            if(ri.Z_Concorrente__c != null)    acquisitoDa =  [Select Id, Name, Z_Descrizione__c from Z_Concorrente_tab__c where Id = :ri.Z_Concorrente__c].Name;

//            risul.add(new Risultati(dtInserim,squadra,acquisitoDa,fattTarget,fattEffettivo,ri.Z_ID_Trattativa__c,ri.Inserito_da__c));
        }
*/
/*
        // Recupero i Preventivi
//        preventivo = new List<Preventivo>();
        preventivoList = [Select Name, Z_Preventivo__c, Z_Progetto__c, Z_Provenienza__c from Z_Progetto_Preventivo__c
                          where Z_Progetto__c=:prg.Id and isDeleted = false];

        for(Z_Progetto_Preventivo__c pp: preventivoList)
        {
            String        prev;

            if(pp.Z_Preventivo__c != null)    prev = [Select Name from Z_Preventivo_Testata__c where Id = :pp.Z_Preventivo__c].Name;

//            preventivo.add(new Preventivo(pp.Name,prev,pp.Z_Provenienza__c));
        }
*/
        // Recupero le Note
        /*
        notePrg = new List<NotePrg>();
        notePrgList = [Select Body, CreatedById, LastModifiedDate, Title from Note where ParentId=:prg.Id and isDeleted = false];

        for(Note n: notePrgList)
        {
            String        dtLastMod;
            String        creatoDa;

            if(n.LastModifiedDate != null)    dtLastMod = DateTime.newInstance(n.LastModifiedDate.year(), n.LastModifiedDate.month(), n.LastModifiedDate.day()).format('dd/MM/yyyy');
            if(n.CreatedById != null)    creatoDa = [select Name from User where Id = :n.CreatedById].Name;

            notePrg.add(new NotePrg('Nota',n.Title,dtLastMod,creatoDa,n.Body));
        }

        // Recupero gli Allegati
        allegatiPrg = new List<NotePrg>();
        allegatiPrgList = [Select CreatedById, LastModifiedDate, Name from Attachment where ParentId=:prg.Id and isDeleted = false];

        for(Attachment a: allegatiPrgList)
        {
            String        dtLastMod;
            String        creatoDa;

            if(a.LastModifiedDate != null)    dtLastMod = DateTime.newInstance(a.LastModifiedDate.year(), a.LastModifiedDate.month(), a.LastModifiedDate.day()).format('dd/MM/yyyy');
            if(a.CreatedById != null)    creatoDa = [select Name from User where Id = :a.CreatedById].Name;

            allegatiPrg.add(new NotePrg('Allegato',a.Name,dtLastMod,creatoDa,''));
        }

        */

        // 20190102 BICSWITCH - ftrapani modifica per recupero nuove note
        // Recupero le Note
        //START relatedlist Note e File
        if(isNote){
            Set<Id> idContentNoteSet = new Set<Id>();
            for(AttachedContentNote acn : prg.AttachedContentNotes){
                idContentNoteSet.add(acn.Id);
            }
            List<ContentNote> notePrgList = [SELECT content, Id, Title, CreatedById, LastModifiedDate FROM ContentNote WHERE Id in :idContentNoteSet];

            notePrg = new List<NotePrg>();
            for(ContentNote n: notePrgList) {
                String        dtLastMod;
                String        creatoDa;

                if(n.LastModifiedDate != null)    dtLastMod = DateTime.newInstance(n.LastModifiedDate.year(), n.LastModifiedDate.month(), n.LastModifiedDate.day()).format('dd/MM/yyyy');
                if(n.CreatedById != null)    creatoDa = [select Name from User where Id = :n.CreatedById].Name;

                String contentString = n.content!=null?n.content.toString().replaceAll('<[/a-zAZ0-9]*>',' ').replaceAll('&nbsp;',' '):'';
                notePrg.add(new NotePrg('Nota',n.Title,dtLastMod,creatoDa,contentString));

            }

            //recupero i files

            Set<Id> idContentDocumentSet = new Set<Id>();
            for(AttachedContentDocument acd : prg.AttachedContentDocuments){
                idContentDocumentSet.add(acd.ContentDocumentId);
            }
            List<ContentDocument> allegatiPrgList = [SELECT Id, Title, CreatedById, LastModifiedDate FROM ContentDocument WHERE Id in :idContentDocumentSet];

            allegatiPrg = new List<NotePrg>();
            for(ContentDocument a: allegatiPrgList) {
                String        dtLastMod;
                String        creatoDa;

                if(a.LastModifiedDate != null)    dtLastMod = DateTime.newInstance(a.LastModifiedDate.year(), a.LastModifiedDate.month(), a.LastModifiedDate.day()).format('dd/MM/yyyy');
                if(a.CreatedById != null)    creatoDa = [select Name from User where Id = :a.CreatedById].Name;

                allegatiPrg.add(new NotePrg('Allegato',a.Title,dtLastMod,creatoDa,''));
            }
        }
        if(isPotenziali){
            potenzialiList = prg.Potenziali__r;
            potenzialiPrg = new List<PotenzialeWrapper>();
            for(Potenziale__c pot : potenzialiList){
                potenzialiPrg.add(new PotenzialeWrapper(pot));
            }
        }
        //END relatedlist Note e File


    }

    public class PotenzialeWrapper {
         public String famiglia {get;set;}
         public String  potenzialeFTC {get;set;}
         public String  prescrittoRR {get;set;}
         public String  baseNegoziata {get;set;}
         public String stato {get;set;}
         public String  venduto {get;set;}

         public PotenzialeWrapper (Potenziale__c pot) {
            this.famiglia = pot.Famiglia__c;
            this.potenzialeFTC = pot.PotenzialeFTC__c!=null?'€ ' + String.valueOf(pot.PotenzialeFTC__c.format()):'';
            this.prescrittoRR = pot.PrescrittoRR__c!=null?'€ ' +  String.valueOf(pot.PrescrittoRR__c.format()):'';
            this.baseNegoziata = pot.BaseNegoziata__c!=null?'€ ' +  String.valueOf(pot.BaseNegoziata__c.format()):'';
            this.stato = pot.Stato__c;
            this.venduto = pot.Venduto__c!=null?'€ ' +  String.valueOf(pot.Venduto__c.format()):'';
         }
    }

    public class ClientiCoinvolti {

        public boolean ledVisible {get;set;}
        public String led {get;set;}
        public String nome {get;set;}
        public String vend {get;set;}
        public String ruolo {get;set;}
        public String reg {get;set;}
        // Roberto 07/04/2017 per dismissione campo referente
        //public String ref {get;set;}
        //public String mans {get;set;}
        // Roberto 07/04/2017 per dismissione campo referente
        //public ClientiCoinvolti (Boolean ledVisible,String led,String nome,String vend,String ruolo,String reg,String ref,String mans) {
        public ClientiCoinvolti (Boolean ledVisible,String led,String nome,String vend,String ruolo,String reg) {

            Schema.DescribeFieldResult fieldResult = Z_Clienti_Coinvolti__c.Z_Ruolo_Cliente__c.getDescribe();
            List<Schema.PicklistEntry> values = fieldResult.getPicklistValues();
            Map<String,String> MapValueLabel = new Map<String,String>();
            for( Schema.PicklistEntry v : values) {
                MapValueLabel.put(v.getValue(),v.getLabel());
            }

            this.ledVisible = ledVisible;
            this.Led = Led;
            this.nome = nome;
            this.vend = vend;
            this.ruolo =  String.isNotBlank(ruolo)?MapValueLabel.get(ruolo):'';
            this.reg = reg;
            // Roberto 07/04/2017 per dismissione campo referente
            //this.ref = ref;
            //this.mans = mans;
        }
    }

    public class TeamAzione {

        public String azione {get;set;}
        public String nomeVendAss {get;set;}
        public String IDVendAss {get;set;}
        public String ruoloVend {get;set;}
        public String dtScadenza {get;set;}
        public String IDAZ {get;set;}

        public TeamAzione (String Azione,String NomeVA,String IDVA,String RuoloVA,String DataScadenza,String Az) {

            this.azione = Azione;
            this.nomeVendAss = NomeVA;
            this.IDVendAss = IDVA;
            this.ruoloVend = RuoloVA;
            this.dtScadenza = DataScadenza;
            this.IDAZ = Az;
        }
    }
/*
//MIRKO MODIFICA
    public class ContributiTeamAzione {

        public String numContr {get;set;}
        public String descrSint {get;set;}
        public String descr {get;set;}
        public String creatoDa {get;set;}
        public String dtCreaz {get;set;}
        public Boolean allegati {get;set;}

        public ContributiTeamAzione (String nC,String descS,String descr,String crDa,String dtCr,Boolean all) {

            this.numContr = nC;
            this.descrSint = descS;
            this.descr = descr;
            this.creatoDa = crDa;
            this.dtCreaz = dtCr;
            this.allegati = all;
        }
    }

    public class VendorList {

        public String lineaPrd {get;set;}
        public String mar1 {get;set;}
        public String mar2 {get;set;}
        public String mar3 {get;set;}
        public Boolean capitolatoBT {get;set;}
        public Boolean progettazKAP {get;set;}

        public VendorList (String lPrd,String m1,String m2,String m3,Boolean capBT,Boolean prgKAP) {

            this.lineaPrd = lPrd;
            this.mar1 = m1;
            this.mar2 = m2;
            this.mar3 = m3;
            this.capitolatoBT = capBT;
            this.progettazKAP = prgKAP;
        }

    }

    public class BaseOfferta {

        public String macrofamiglia {get;set;}
        public String squadra {get;set;}
        public String valPotenz {get;set;}
        public String codPrev {get;set;}
        public String inseritoDa {get;set;}

        public BaseOfferta (String mFam,String sq,String pot,String cPrev,String insDa) {

            this.macrofamiglia = mFam;
            this.squadra = sq;
            this.valPotenz = pot;
            this.codPrev = cPrev;
            this.inseritoDa = insDa;

        }

    }

    public class PrevisioniDiFatturato {

        public String macrofamiglia {get;set;}
        public String squadra {get;set;}
        public String anno {get;set;}
        public String trimestre {get;set;}
        public String valPotenz {get;set;}
        public String codPrev {get;set;}
        public String inseritoDa {get;set;}

        public PrevisioniDiFatturato (String mFam,String sq,String an,String trim,String pot,String cPrev,String insDa) {

            this.macrofamiglia = mFam;
            this.squadra = sq;
            this.anno = an;
            this.trimestre = trim;
            this.valPotenz = pot;
            this.codPrev = cPrev;
            this.inseritoDa = insDa;

        }

    }

    public class Risultati {

        public String dtInserimento {get;set;}
        public String squadra {get;set;}
        public String acquisitoDa {get;set;}
        public String fattTarget {get;set;}
        public String fattEff {get;set;}
        public String idTratt {get;set;}
        public String inseritoDa {get;set;}

        public Risultati (String dtIns,String sq,String acqDa,String fattT,String fattE,String idTr,String insDa) {

            this.dtInserimento = dtIns;
            this.squadra = sq;
            this.acquisitoDa = acqDa;
            this.fattTarget = fattT;
            this.fattEff = fattE;
            this.idTratt = idTr;
            this.inseritoDa = insDa;

        }

    }

    public class Preventivo {

        public String numPrev {get;set;}
        public String prev {get;set;}
        public String usatoIn {get;set;}

        public Preventivo (String nPrev,String pr,String usIn) {

            this.numPrev = nPrev;
            this.prev = pr;
            this.usatoIn = usIn;

        }

    }
// MIRKO FINE
*/
    public class NotePrg {

        public String tipoN  {get;set;}
        public String titoloN {get;set;}
        public String dtUltimaMod {get;set;}
        public String creatoDa {get;set;}
        public String descrizioneN {get;set;}

        public NotePrg (String tipo,String titolo,String dtUltMod,String creaDa,String descr) {

            this.tipoN = tipo;
            this.titoloN = titolo;
            this.dtUltimaMod = dtUltMod;
            this.creatoDa = creaDa;
            this.descrizioneN = descr;

        }

    }
}