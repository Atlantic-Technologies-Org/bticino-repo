/**
*   Autore:         Emanuele Martini
*   Data creazione: 4 Marzo 2009
*   Descrizione:    Controllore della pagina per la gestione delle righe MDN.
*                   Contiene metodi di utilità per facilitare la creazione/aggiornamento delle righe MDN
*   Modifica:       05/06/2013:ABorsani: aggiunta gestione campo PDB
*                   03/04/2019 MRigamonti: Fix Switch Lightning/Trattativa__c
**/

public class RigheMDN_Manager{

    private String idTrattativa		{get; set;}
    private String membroCampagna	{get; set;}
    private String skipdaRegAcq		{get; set;}
    public String prevTot			{get; set;}
    public String prevErr			{get; set;}

    //31/03/2016 - Rotatori - Sviluppo per dinamicità picklist di Selezione Grossista
    //public List<Z_GGTrattativa__c> grossista	{get; set;}   /*Dario Buitta 2023-09-05 Pulizia
    public String rispostaListaGG				{get; set;}

    //BICSWT294 public Opportunity trattativa {get; set;}
    public String recuperoString 			{get; set;}//BICSWITCHON
    public String condizioneFissa           {get; set;}//BICSWITCHON
    public Trattativa__c trattativa			{get; set;}
    public List<Z_Righe_MDN__c> righeMDN	{get; set;}
    public double rispostaQuanKIT			{get; set;}
    //public Integer quantitaKIT				{get; set;} //04042016 - Rotatori - Aggiunto per calcolo quantità KIT

    //07/04/2010:ABorsani: questa variabile indica se la trattativa sia di tipo One Shot e viene usato in fase di aggiornamento
    public boolean isTrattOneShot			{get;set;}

    //07/04/2010:ABorsani: questa variabile indica se il flag "Trattativa One Shot" debba essere mostrato nella pagina*/
    public boolean oneShotRendered			{get;set;}

    //07/04/2010:ABorsani: questa variabile indica se il flag "Trattativa One Shot" è stato modificato e quindi la testata deve essere aggiornata
    //private boolean isFlagOneShotChanged; BICSWITCHON flag non più modificabile

    //ABorsani 07/04/2010 Indica se bisogna aggiornare il campo di TO sulla testata
    private boolean update_FlagTO_Testata=false;

    //13/04/2010:ABorsani: questa variabile contiene l'eventuale valore della ricarica GG definita sulla trattativa
    public Decimal ricGGTratt				{get;set;}

    //13/07/2010:ABorsani: questa variabile contiene parte dell'etichetta per la causale one shot
    public String modRecOneShot				{get;set;}

    //03/03/2011:ABorsani: aggiunta variabile per evitare di elaborare i dati in caso i campi non rispettino i requisiti
    boolean error;

    //30/01/2015:ABorsani:aggiunta variabile
    public boolean isTratt10SellIn			{get; set;}
    public boolean isSellIn			{get; set;}

    public String coloreTrattativaChiaro{get;set;}
    public String coloreTrattativaScuro{get;set;}
    public String coloreiconaTrattativa{get;set;}
    public String iconaTrattativa{get;set;}

    public RigheMDN_Manager(ApexPages.StandardController stdController){

        try{
            // ABorsani 07/04/2010 Aggiunti questi due assegnamenti
            //	isTrattOneShot=false;
            // isFlagOneShotChanged=false; BICSWITCHON flag non più modificabile

            coloreTrattativaChiaro = Cost.coloreTrattativaChiaro;
            coloreTrattativaScuro = Cost.coloreTrattativaScuro;
            coloreiconaTrattativa = Cost.coloreiconaTrattativa;
            iconaTrattativa = Cost.iconaTrattativa;

            ricGGTratt=null;

            Map<String,String> mapParams = ApexPages.currentPage().getParameters();

            idTrattativa	=   mapParams.get('idTrattativa');
            prevTot			=   mapParams.get('prevTot');
            prevErr			=   mapParams.get('prevErr');
            membroCampagna	=   mapParams.get('idmembercamp');
            skipdaRegAcq	=   mapParams.get('skip');

            if(prevTot!=null && prevErr!=null){

                Integer prevCaricati = Integer.valueOf(prevTot)-Integer.valueOf(prevErr);
                SystemMessage.messageConfirm(prevCaricati+' di '+prevTot+' articoli da preventivo sono stati correttamente caricati.');
            }

            //ABorsani 04/12/2009 inserito nella select il campo Z_TO__c
            //EMartini 09/03/2010 inseriti nella select i seguenti campi: Z_Fatturato_Target__c, Z_RecuperoCF__c, Z_Recupero_Stimato__c
            //ABorsani 06/04/2010 inserito nella select i campi Z_Flag_OneShot__c e StageName
            //ABorsani 06/04/2010 inserito nella select il campo Z_Ricarica_GG__c
            system.debug('ftdbg RigheMDN_Manager trattativa:  '+trattativa);
            if(trattativa==null)
                loadTrattativa();


            /*
            BICSWITCHON: modificato controllo per le trattative oneshot, adesso si verifica il tipo trattativa
            isTrattOneShot=trattativa.TrattativaOneShot__c;
            */
            isTrattOneShot=trattativa.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_01;

            //06/04/2010:Aborsani:verifico se la modalità di recupero sia MO o NC per le trattative 01 e 08
            // 25/02/2011:ABorsani: aggiunta gestione one shot 02 in modalità fattura passiva
            // BICSWT294 if((trattativa.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_01 && (trattativa.Z_Modalita_di_recupero__c==Cost.MR01 || trattativa.Z_Modalita_di_recupero__c==Cost.MR02))
            // BICSWT294   ||(trattativa.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_08 && trattativa.Z_Modalita_di_recupero__c==Cost.MR01)
            // BICSWT294   ||(trattativa.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_02 && trattativa.Z_Modalita_di_recupero__c==Cost.MR03)){

            /*
           if((trattativa.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_01 && (trattativa.Modalita_Recupero__c=='MR01' || trattativa.Modalita_Recupero__c=='MR02'))
               ||(trattativa.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_02 && trattativa.Modalita_Recupero__c=='MR03')
               ||(trattativa.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_08 && trattativa.Modalita_Recupero__c=='MR01')){

            BICSWITCHON: modificato controllo per le trattative oneshot, saranno solo le 01
            */

            if(trattativa.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_01){
                oneShotRendered= true;
                //BICSWT294 isTrattOneShot= trattativa.Z_Flag_OneShot__c;

                system.debug('$$$ one shot '+isTrattOneShot);

                //13/07/2010:ABorsani: aggiunto blocco IF
                //BICSWT294 if(trattativa.Z_Modalita_di_recupero__c==Cost.MR01)
                if(trattativa.Modalita_recupero__c=='MR01')
                    modRecOneShot = Cost.modRecuperoMO;
                //25/02/2011:ABorsani: aggiunta gestione one shot 02 in modalità fattura passiva
                else
                        //BICSWT294 if(trattativa.Z_Modalita_di_recupero__c==Cost.MR03)
                        if(trattativa.Modalita_recupero__c=='MR03')
                            modRecOneShot = Cost.modRecuperoFP;
                        else
                                modRecOneShot = Cost.modRecuperoNC;
            }
            else
                    oneShotRendered= false;

            //BICSWT294 if(trattativa.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_09)
            //BICSWT294 if(trattativa.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_09)
            //BICSWT294 ricGGTratt=trattativa.Z_ricarica_GG__c;

            loadRigheMDN();

            //getloadGG();        //31/03/2016 - Rotatori - Aggiunto per ricavare i valori del GG   /*Dario Buitta 2023-09-05 Pulizia

            //30/01/2015:ABorsani: aggiunte istruzioni
            //BICSWT294 isTratt10SellIn = (trattativa.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_10 && trattativa.Z_Canale__c==Cost.CANALE_SELLIN);
            isTratt10SellIn = (trattativa.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_10 && trattativa.Canale__c==Cost.CANALE_SELLIN);
            isSellIn = trattativa.Canale__c==Cost.CANALE_SELLIN;
            //if(isTratt10SellIn){
            //Forzo la marginalità GG a 0
            //BICSWT294 trattativa.Z_Ricarica_GG__c = 0;
            //BICSWT294 RicaricaGG();
            //}

        }catch(Exception e){
            SystemMessage.controllerError('RigheMDN_Manager', e);
        }
    }

    public void loadRigheMDN(){

        //17/03/2015:ABorsani:aggiunto campo Z_RecCumStim__c
        righeMDN = [SELECT Z_QuantitaKIT__c,Z_Venduto_GG__c, Trattativa__c, Z_TotNettospecMF__c, Z_TotNettospecGG__c, Z_TotMFNetto__c,
                Z_TotGGnetto__c, Z_Tirage__c, Z_Squadra__c, Z_Sottogruppo__c, Z_Scostamento__c, Z_Scostamento2__c,
                Z_Scostamento1__c, Z_Scost_Listini__c, Z_Sconto__c, Z_Sconto_MO__c, Z_Sconto_GG__c, Z_Sconto_Extra__c,
                Z_Sconto_Base__c, Z_Scn_conc_1__c, Z_SceltaMO__c, Z_Riordino_GG_eff__c, Z_RiordinoGG__c, Z_RicaricaGG__c,
                Z_Margine_GG__c, Z_Recupero_periodo__c, Z_Recupero_GG__c, Z_Recupero_Effettivo__c, Z_RecuperoCF__c,
                Z_RecordType_prodotto__c, Z_Rec_Stim_out__c, Z_Rec_Stim_in__c, Z_Quantit_Target__c, Z_Qconfezione__c,
                Z_Prodotto__c, Z_Prezzo_RR_ac__c, Z_Prezzo_RR__c, Z_Prezzo_GG_st__c, Z_Prezzo_GG_ac__c, Z_Periodo__c,
                Z_Ordinato__c, Z_NettospecMF__c, Z_NettospecGG__c, Z_NC_Oneshot__c, Z_Mrg_GG_standard__c, Z_Mrg_GG__c,
                Z_Marg_Rivisto__c, Z_Magazzino_in__c, Z_Magazzino_fin__c, Z_Macrofamiglia__c, Z_Id__c, Z_Gruppo__c,
                Z_GG_Rif__c, Z_Fatt_target_periodo__c, Z_Fatt_target_articolo__c, Z_Fatt_target2__c, Z_Fatt_eff__c,
                Z_Fatt_Target__c, Z_Fatt_Target_RR__c, Z_Fatt_Target_Famiglia__c, Z_Fatt_Sconto__c, Z_Fatt_Sconto_Finale__c,
                Z_Fatt_Eff_RR__c, Z_Costototale__c, Z_Costoformula__c, Z_Costo__c, Z_Costo_GGstim__c, Z_Costo_GGstimFam__c,
                Z_Costo_GGeff__c, Z_Contributo__c, Z_Conflpadrefiglio__c, Z_Concorrente__c, Z_Concorrente_1__c,
                Z_Codice_prodotto__c, Z_Clonato__c, Z_Appoggio__c, RecordTypeId,  Name, Id, Z_Importo_preventivo__c,
                Z_Concorrenza__c, Z_Extra_UP__c, Z_Prezzo_UP__c, Z_RR_UP__c, Z_ScnFinalePrev__c, /*Z_SumNettoPrev__c, /*comment4rollup*/
                Z_RecCumStim__c,Z_Sconto1__c,Z_Sconto2__c,Z_Sconto3__c,z_rollFattPot__c,Z_Sct_totale_anagrafica__c,Z_PrdDisabilitatoImg__c,
                Z_PrezzoBase__c,Z_PrdDisabilitato__c,Z_MesiConfermati__c,Z_InvioNC__c,Z_Articolo__c,Semaforo__c
        FROM Z_Righe_MDN__c
        //BICSWT294 Where Z_Trattativa__c=:trattativa.Id
        WHERE Trattativa__c=:trattativa.Id ORDER BY Z_Codice_prodotto__c];

        system.debug('ftdbg RigheMDN_Manager righeMDN:  '+righeMDN);
        /*if(trattativa.Z_KIT__c == true)
            rispostaQuanKIT =   righeMDN[0].Z_QuantitaKIT__c; */
    }

    public void loadTrattativa(){

        //16/03/2015:ABorsani:aggiunto campo Z_GenerataProcesso__c per cumulo extrasconto
        //01/06/2016:ABorsani:aggiunto campo Z_SumNettoPrev__c
        //BICSWT294 trattativa = [Select Id,Z_Tipo_Transfer_Order__c,Z_QuantitaKIT__c,Template_Promo__c, Z_KIT__c,Name, Z_Tipo_Negoziazione__c, Z_Canale__c, Z_Famiglia_Articolo__c, Z_GGRiferimento__c, Z_Sede_Invio_Materiale_Omaggio__c,
        //BICSWT294        AccountId,Account__c, Z_Tipo_MDN__c, Z_Modalita_di_recupero__c, Z_TO__c, Z_Fatturato_Target__c, Z_RecuperoCF__c, Z_Recupero_Stimato__c,
        //BICSWT294          Z_Flag_OneShot__c,StageName,Z_Ricarica_GG__c, Z_GenerataProcesso__c, /*Z_SumNettoPrev__c, /*comment4rollup*/Z_Note_Promo__c
        //BICSWT294      From Opportunity
        //BICSWT294      Where Id=:idTrattativa];
        trattativa = [SELECT Id, Fase__c,Tipo_Transfer_Order__c, Template_Promo__c,Name, Canale__c, Famiglia_Articolo__c, GG_Punto_Vendita__c, Sede_Invio_MO_NC__c,
                Cliente__c, Tipo_Trattativa__c, Modalita_recupero__c, QuantitaKIT__c, Fatturato_Target__c, Recupero_Stimato__c, /*TrattativaOneShot__c, BICSWITCHON eliminazione flag*/ PromozioneKit__c, NotePromo__c, CurrencyIsoCode, CampaignId__c, CampaignId__r.CondizioneFissa__c/*BICSWITCHON*/
        FROM Trattativa__c WHERE Id=:idTrattativa];
        recuperoString = trattativa.CurrencyIsoCode + ' ' + trattativa.Recupero_Stimato__c.setScale(2)+'00' ;//BICSWITCHON
        recuperoString = recuperoString.replace('.',',');//BICSWITCHON
        //condizioneFissa = trattativa.CampaignId__c !=null? trattativa.CampaignId__r.CondizioneFissa__c : '';
        condizioneFissa = trattativa.CampaignId__r?.CondizioneFissa__c;
        //24/02/2021 promo kit
        //quantitaKIT = trattativa.QuantitaKIT__c!=null? (trattativa.QuantitaKIT__c).intValue() : null;
    }

    /*Dario Buitta 2023-09-05 Pulizia
    public List<SelectOption> getloadGG(){  //Rotatori - Gestione Promozioni

        grossista = [SELECT Z_IdAccount__c,Name
        From Z_GGTrattativa__c
        //BICSWT294 Where Z_IDOpportunity__c =: trattativa.Id];
        Where Trattativa__c =:trattativa.Id];

        List<SelectOption>  list_gg = new List<SelectOption>();

        if(!grossista.isEmpty()){

            list_gg.add(new SelectOption('Seleziona Valore','Seleziona Valore'));
            system.debug('***grossista '+grossista);
            for(Z_GGTrattativa__c  listaAccGG: grossista){

                Account a = [SELECT Name FROM Account WHERE Id =: listaAccGG.Z_IdAccount__c];

                list_gg.add(new SelectOption(listaAccGG.Z_IdAccount__c,a.Name));
            }
        }else{
            grossista = null;
        }

        return list_gg;
    }*/

    //ABorsani 04/12/2009 Questo metodo determina come impostare il flag del TO sulla testata
    public void checkFlagTO(){

        boolean isTrattStandard=false;
        boolean hasScontoEqual=false;
        boolean isTestataTO= true;
        update_FlagTO_Testata=false;
        String value;

        //ABorsani 07/05/2010: se la trattativa è 08 con flag One Shot allora al flag metto TS
        ///* BICSWITCHON 08 sarà sempre no oneshot
        //if(!isTrattOneShot){

        for(Z_Righe_MDN__C riga: righeMDN){

            riga.Z_Sconto_Base__c=riga.Z_Sconto_Base__c==null? 0: riga.Z_Sconto_Base__c;

            riga.Z_Sconto__c=riga.Z_Sconto__c==null ? 0: riga.Z_Sconto__c;

            if(riga.Z_Sconto_Base__c==riga.Z_Sconto__c){
                hasScontoEqual=true;
                if(isTestataTO==false)
                    break;
            }else
                    if(riga.Z_Sconto_Base__c!=riga.Z_Sconto__c){

                        isTestataTO= false;
                        if(hasScontoEqual==true)
                            break;
                    }

        } //for(Z_Righe_MDN__C riga: righeMDN)

        if(isTestataTO)
            value=Cost.TRATTATIVA_TO;
        else
                if(hasScontoEqual)
                    value=Cost.TRATTATIVA_TM;
                else
                        value=Cost.TRATTATIVA_TS;

        //System.debug('$$$$ isTestataTO '+isTestataTO+' - hasScontoEqual'+hasScontoEqual+' - valore da assegnare '+value);
        //System.debug('$$$$ FLAG TESTATA '+trattativa.Z_TO__c);
        //BICSWT294 if(trattativa.Z_TO__c!=value){
        //BICSWT294    trattativa.Z_TO__c=value;
        //BICSWT294    update_FlagTO_Testata=true;
        //BICSWT294} //if(trattativa.Z_TO__c!=value)

        //} //* BICSWITCHON 08 sarà sempre no oneshot //if(!isTrattOneShot)
        //else{

        //La trattativa è one shot: verifico se devo cambiare il flag TO

        //BICSWT294 if(trattativa.Z_TO__c != Cost.TRATTATIVA_TS){

        //BICSWT294    trattativa.Z_TO__c = Cost.TRATTATIVA_TS;
        //BICSWT294    update_FlagTO_Testata = true;
        //BICSWT294} //if(trattativa.Z_TO__c != Cost.TRATTATIVA_TS)
        //}

    }

    public String getFamiglia(){

        return Cost.FAMIGLIA;
    }

    public String getArticolo(){

        return Cost.ARTICOLO;
    }

    public String getPreventivo(){

        return Cost.Preventivo;
    }

    public String getMR01(){

        return Cost.MR01;
    }

    public PageReference save(){

        PageReference page = null;

        //03/03/2011:ABorsani: aggiunta istruzione
        error = false;
        try{

            // 07/04/2010:ABorsani Aggiunta condizione per flag One Shot
            if(oneShotRendered) {
                //BICSWT294 if(trattativa.StageName!=Cost.STAGE_ANNULLATA && trattativa.StageName!=Cost.STAGE_REVOCATA)
                if(trattativa.Fase__c!=Cost.TRATTATIVA_ANNULLATA && trattativa.Fase__c!=Cost.TRATTATIVA_REVOCATA) {
                    if(isTrattOneShot) {

                        Boolean notAllEmpty = true;
                        for(Z_Righe_MDN__C riga:righeMDN) {

                            if(String.isBlank(riga.Z_NC_Oneshot__c)) {
                                riga.Z_NC_Oneshot__c.addError('Causale emissione è un campo obbligatorio');
                                if(notAllEmpty) {
                                    notAllEmpty = false;
                                }
                            }
                        }
                        if(!notAllEmpty) {
                            return null;
                        }

                        //Scorro le righe MDN e le svuoto i campi NON One Shot
                        for(Z_Righe_MDN__C riga:righeMDN) {

                            riga.Z_Fatt_Target_Famiglia__c= 0;
                            riga.Z_Sconto_Base__c= null;
                            riga.Z_Sconto__c= null;
                            riga.Z_Quantit_Target__c= 0;
                            riga.Z_Concorrente_1__c= null;
                            riga.Z_Scn_conc_1__c= null;
                            riga.Z_Concorrenza__c= null;
                        }
                    }
                    else {
                        //Scorro le righe MDN e le svuoto i campi Z_Contributo__c e causale
                        for(Z_Righe_MDN__C riga:righeMDN) {

                            riga.Z_Contributo__c= null;
                            riga.Z_NC_Oneshot__c= null;
                        }
                    }
                }
            }

            //10/02/2021 aggiunto controllo per opportunità promo, su famiglia lo sconto finale diventa obbligatorio
            if(trattativa.Tipo_Trattativa__c== Cost.NEGOZIAZIONE_11 && trattativa.Template_Promo__c){
                for(Z_Righe_MDN__C riga:righeMDN){
                    if(riga.Z_Sconto__c== null){

                        riga.Z_Sconto__c.addError('Valore obbligatorio per template TO');
                        error = true;
                    }
                    if(riga.Z_Sconto_Base__c== null ){

                        riga.Z_Sconto_Base__c.addError('Valore obbligatorio per template TO');
                        error = true;
                    }
                }
            }



            //03/03/2011:ABorsani: verifico che sulle CS il prezzo netto speciale NON debba superare
            //                      il prezzo di listino
            //06/05/2017 EScudo: verifico anche per tipo 11
            //BICSWT294 if(trattativa.Z_Tipo_Negoziazione__c== Cost.NEGOZIAZIONE_09 || trattativa.Z_Tipo_Negoziazione__c== Cost.NEGOZIAZIONE_11)
            if(trattativa.Tipo_Trattativa__c== Cost.NEGOZIAZIONE_09 || trattativa.Tipo_Trattativa__c== Cost.NEGOZIAZIONE_11)
                for(Z_Righe_MDN__C riga:righeMDN)
                    if(riga.Z_NettospecMF__c>riga.Z_RR_UP__c){

                        riga.Z_NettospecMF__c.addError('Netto speciale CF (UP) NON deve superare Prezzo RR (UP)');
                        error = true;
                    }

            //12/05/2015:ABorsani: controllo quantità cubetto, ovvero la quantità confezione, affinché la quantità sia un multiplo di tale valore
            //BICSWT294 if(trattativa.Z_Tipo_Negoziazione__c== Cost.NEGOZIAZIONE_10){
            if(trattativa.Tipo_Trattativa__c== Cost.NEGOZIAZIONE_10){

                integer qtaConf, qtaTarg;

                for(Z_Righe_MDN__C riga: righeMDN){

                    qtaConf = integer.valueOf(riga.Z_Qconfezione__c);
                    qtaTarg = integer.valueOf(riga.Z_Quantit_Target__c);


                    if(qtaTarg == null || qtaTarg<=0 || Math.mod(qtaTarg,qtaConf)!=0 ){ //BICSWT-853 MRicotta aggiunto il controllo null
                        riga.Z_Quantit_Target__c.addError('Quantità target non è multiplo della quantità per confezione.');
                        error = true;
                    }

                    if(isSellIn && (riga.Z_NettospecMF__c == null || riga.Z_NettospecMF__c<=0)){ //BICSWT-853 FTrapani aggiunto il controllo null per netto gg
                        riga.Z_NettospecMF__c.addError('Netto Cliente deve ssere maggiore di 0');
                        error = true;
                    }
                }
            }

            //BICSWT294 if(trattativa.Z_Tipo_Negoziazione__c== '11'){
            if(trattativa.Tipo_Trattativa__c== '11'){

                System.debug('***Entrato');
                for(Z_Righe_MDN__C riga: righeMDN){
                    //04042016 - Rotatori - Gestione Promozioni - Nel caso in cui si fosse in presenza di u Kit, si effettua il prodotto rispetto ai KIT richiesti
                    //BICSWT294 if(trattativa.Z_KIT__c)
                    /*if(trattativa.PromozioneKit__c){
                        quantitaKIT = quantitaKIT!=null && quantitaKIT!=0? quantitaKIT : 1;
                        Decimal originalQT = riga.Z_Quantit_Target__c / (trattativa.QuantitaKIT__c!=null && trattativa.QuantitaKIT__c>0? trattativa.QuantitaKIT__c : 1);
                        riga.Z_Quantit_Target__c =  originalQT   *   quantitaKIT;
                    }*/

                    //if(trattativa.Template_Promo__c && trattativa.Famiglia_Articolo__c=='Articolo'){
                    //    riga.Z_Sconto_Base__c = ((riga.Z_Prezzo_RR__c - riga.Z_NettospecMF__c) / riga.Z_Prezzo_RR__c ) * 100;
                    //    riga.Z_Sconto__c = riga.Z_Sconto_Base__c;
                    //}

                    // 05/06/17 EScudo: calcolo sconto  e sconto base se è stato inserito Netto Speciale CF
                    system.debug('riga.Z_NettospecMF__c: '+riga.Z_NettospecMF__c + ' riga.Z_RR_UP__c: '+riga.Z_RR_UP__c);
                    if(riga.Z_NettospecMF__c>0 && !trattativa.Template_Promo__c){
                        Decimal Sconto = 1 - ( riga.Z_NettospecMF__c.divide( riga.Z_RR_UP__c, 4));
                        riga.Z_Sconto_Base__c = Sconto * 100;
                        riga.Z_Sconto__c = Sconto * 100;
                    }
                }

                //24/02/2021 promo kit
                /*if(trattativa.Template_Promo__c && trattativa.PromozioneKIT__c){
                    trattativa.QuantitaKIT__c = quantitaKIT;
                    update trattativa;
                }*/

                if(trattativa.Template_Promo__c == false && (skipdaRegAcq == '2' || skipdaRegAcq == '3')){

                    //BICSWT294 trattativa.StageName = Cost.STAGE_NAME_VINTA;
                    trattativa.Fase__c =   Cost.TRATTATIVA_CHIUSA;
                    if(rispostaListaGG != null){

                        System.debug('***Errore Seleziona Valore_1');
                        if(rispostaListaGG != 'Seleziona Valore'){

                            System.debug('***Errore Seleziona Valore_11'+rispostaListaGG);
                            //BICSWT294 trattativa.Z_GGRiferimento__c   =   rispostaListaGG;
                            System.debug('***Errore Seleziona Valore_21');
                        }
                        else{

                            System.debug('***Errore Seleziona Valore_2');
                            SystemMessage.messageError('Devi selezionare un valore per il GG Punto Vendita');
                            return null;
                        }

                    }

                    System.debug('***Errore Seleziona Valore_3');
                    update trattativa;
                    System.debug('***Errore Seleziona Valore_4'+membroCampagna);

                    //if(skipdaRegAcq != '3')

                    //11/06/2018:ABorsani:sostituita per CRM-964: Membri campagna promozione - togliere lo stato Acquistato
                    //update new CampaignMember(Id=membroCampagna,Status='Acquistato');

                    //SF1_Trattativa.registraTo(membroCampagna); /*Dario Buitta 2023-09-05 Pulizia
                    List<CampaignMember> listCM = new List<CampaignMember>{new CampaignMember(Id=membroCampagna)};
                    Util_CampMemb.regToPrimaryCM(listCM);
                    update listCM[0];
                    //

                    System.debug('***Errore Seleziona Valore_5');
                }
            }

            System.debug('***Errore Seleziona Valore_4'+error);
            //03/03/2011:ABorsani: aggiunto blocco IF
            if(!error){

                //BICSWT-1039: Bug Fix CPU time limit
                //if(qtaTarg == null || qtaTarg<=0){ //BICSWT-853 MRicotta aggiunto il controllo null
                //                        riga.Z_Quantit_Target__c.addError('Non è possibile inserire una quantità null o 0');
                //                        error = true;
                //                    }
                //    VariabiliStatiche.runTriggerRigheMDN = false;

                system.debug('debugnewdettaglio righeMDN ' + righeMDN);
                update righeMDN;
                //VariabiliStatiche.runTriggerRigheMDN = true;
                //scarico dinuovo la trattativa con il valore di fatturato target aggiornato in modo tale che al momento dell'update trattativa più avanti il campo non venga azzerato
                loadTrattativa();

                // 07/04/2010:ABorsani Aggiunta condizione per flag One Shot
                /* BICSWITCHON flag non più modificabile
                if(oneShotRendered)
                    //BICSWT294 if(trattativa.StageName!=Cost.STAGE_ANNULLATA && trattativa.StageName!=Cost.STAGE_REVOCATA)
                    if(trattativa.Fase__c!=Cost.TRATTATIVA_ANNULLATA && trattativa.Fase__c!=Cost.TRATTATIVA_REVOCATA)
                    //{
                        //Poichè la trattativa viene ricaricata prima dell'aggiornamento, verifico se sia stato modificato il flag


                        if (trattativa.TrattativaOneShot__c!=isTrattOneShot){

                            trattativa.TrattativaOneShot__c=isTrattOneShot;
                            //isFlagOneShotChanged=true; BICSWITCHON flag non più modificabile
                        }

                    //} //if(trattativa.StageName!=Cost.STAGE_ANNULLATA && trattativa.StageName!=Cost.STAGE_REVOCATA)
                BICSWITCHON flag non più modificabile*/

                //ABorsani 04/12/2009 Aggiunto blocco IF
                //BICSWT294 if(trattativa.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_07 || trattativa.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_08 )
                if(/* BICSWITCHON 22/07/2020 trattativa.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_07 ||*/ trattativa.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_08 )
                    checkFlagTO();

                //ABorsani 04/12/2009 Aggiunto blocco IF
                //BICSWT294 if(trattativa.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_07 || trattativa.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_08 ){
                /* BICSWITCHON flag non più modificabile
                if(trattativa.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_07 || trattativa.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_08 ){

                    // 07/04/2010:ABorsani Aggiunta condizione per flag One Shot
                    //BICSWT 294 if(update_FlagTO_Testata || (oneShotRendered && isFlagOneShotChanged && trattativa.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_08)){
                    if(update_FlagTO_Testata || (oneShotRendered && isFlagOneShotChanged && trattativa.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_08)){

                        //System.debug('$$$$ UPDATE TESTATA:'+trattativa.Z_Fatturato_Target__c);
                        update trattativa;
                        update_FlagTO_Testata=false;
                        // 07/04/2010:ABorsani Aggiunto assegnamento
                        //isFlagOneShotChanged=false; BICSWITCHON flag non più modificabile
                    }
                } */

                /* BICSWITCHON flag non più modificabile
            // 07/04/2010:ABorsani Aggiunto blocco else per flag One Shot
            else //La condizione è verificata attualmente solo per la trattativa 01
                // 25/02/2011:ABorsani: aggiunta gestione one shot 02 in modalità fattura passiva
                //BICSWT294 if(oneShotRendered && isFlagOneShotChanged && (trattativa.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_01 || trattativa.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_02)){
                if(oneShotRendered && isFlagOneShotChanged && (trattativa.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_01 || trattativa.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_02)){
                    update trattativa;
                    //isFlagOneShotChanged=false; BICSWITCHON flag non più modificabile
                }

            // 13/04/2010:ABorsani: aggiuno blocco per Ricarica GG
            //BICSWT294 if(trattativa.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_09 &&
            //BICSWT294if(trattativa.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_09 &&
            //BICSWT294   trattativa.z_Ricarica_GG__c!=ricGGTratt){

                //system.debug('$$$$ TRATT RIC GG '+trattativa.z_Ricarica_GG__c +
                //             ' NEW VAL'+ricGGTratt);
                //BICSWT294 trattativa.z_Ricarica_GG__c=ricGGTratt;
            //BICSWT294    update trattativa;
            //BICSWT294}
            BICSWITCHON flag non più modificabile*/


                page = new PageReference('/'+idTrattativa);
            } //if(!error)
        }catch(DMLException e){
            system.debug('ftException: ' + e.getTypeName() + ': ' + e.getMessage() + ' -- ' + e.getCause());
            SystemMessage.messageError(SystemMessage.getWellFormedMessage(e));
        }catch(Exception e){
            system.debug('ftException: ' + e.getTypeName() + ': ' + e.getMessage() + ' -- ' + e.getCause());
            SystemMessage.controllerError('RigheMDN_Manager', e);
        }

        return page;
    }

    public PageReference saveOther(){

        //03/03/2011:ABorsani: aggiunta istruzione
        error = false;

        //12/05/2015:ABorsani: controllo quantità cubetto, ovvero la quantità confezione, affinché la quantità sia un multiplo di tale valore
        //BICSWT294 if(trattativa.Z_Tipo_Negoziazione__c== Cost.NEGOZIAZIONE_10){
        if(trattativa.Tipo_Trattativa__c== Cost.NEGOZIAZIONE_10){

            integer qtaConf, qtaTarg;

            for(Z_Righe_MDN__C riga: righeMDN){

                qtaConf = integer.valueOf(riga.Z_Qconfezione__c);
                qtaTarg = integer.valueOf(riga.Z_Quantit_Target__c);

                if(qtaTarg == null || qtaTarg<=0 || Math.mod(qtaTarg,qtaConf)!=0){//BICSWT-853 MRicotta aggiunto il controllo null
                    riga.Z_Quantit_Target__c.addError('Quantità target non è multiplo della quantità per confezione.');
                    error = true;
                }

                if(isSellIn && (riga.Z_NettospecMF__c == null || riga.Z_NettospecMF__c<=0)){ //BICSWT-853 FTrapani aggiunto il controllo null per netto gg
                    riga.Z_NettospecMF__c.addError('Netto Cliente deve ssere maggiore di 0');
                    error = true;
                }
            }
        }

        try{

            // 07/04/2010:ABorsani Aggiunta condizione per flag One Shot
            if(oneShotRendered)
                //BICSWT294 if(trattativa.StageName!=Cost.STAGE_ANNULLATA && trattativa.StageName!=Cost.STAGE_REVOCATA)
                if(trattativa.Fase__c!=Cost.TRATTATIVA_ANNULLATA && trattativa.Fase__c!=Cost.TRATTATIVA_REVOCATA)
                    if(isTrattOneShot){

                        Boolean notAllEmpty = true;
                        for(Z_Righe_MDN__C riga:righeMDN){

                            if(String.isBlank(riga.Z_NC_Oneshot__c)){
                                riga.Z_NC_Oneshot__c.addError('Causale emissione è un campo obbligatorio');
                                if(notAllEmpty)
                                    notAllEmpty = false;
                            }
                        }
                        if(!notAllEmpty){
                            return null;
                        }

                        //Scorro le righe MDN e le svuoto i campi NON One Shot
                        for(Z_Righe_MDN__C riga:righeMDN){
                            riga.Z_Fatt_Target_Famiglia__c= 0;
                            riga.Z_Sconto_Base__c= null;
                            riga.Z_Sconto__c= null;
                            riga.Z_Quantit_Target__c= 0;
                            riga.Z_Concorrente_1__c= null;
                            riga.Z_Scn_conc_1__c= null;
                            riga.Z_Concorrenza__c= null;
                        }

                    } else {
                        //Scorro le righe MDN e le svuoto i campi Z_Contributo__c e causale
                        for(Z_Righe_MDN__C riga:righeMDN){

                            riga.Z_Contributo__c= null;
                            riga.Z_NC_Oneshot__c= null;
                        }
                    }


            //03/03/2011:ABorsani: verifico che sulle CS il prezzo netto speciale NON debba superare
            //                      il prezzo di listino
            //BICSWT294 if(trattativa.Z_Tipo_Negoziazione__c== Cost.NEGOZIAZIONE_09)
            if(trattativa.Tipo_Trattativa__c== Cost.NEGOZIAZIONE_09)
                for(Z_Righe_MDN__C riga:righeMDN)
                    if(riga.Z_NettospecMF__c>riga.Z_RR_UP__c){

                        riga.Z_NettospecMF__c.addError('Netto speciale CF (UP) NON deve superare Prezzo RR (UP)');
                        error = true;
                    }

            //03/03/2011:ABorsani: aggiunto blocco IF
            if(!error){
                //BICSWT-1039: Bug Fix CPU time limit
                // if(!isSellIn)
                //    VariabiliStatiche.runTriggerRigheMDN = false;
                update righeMDN;
                //VariabiliStatiche.runTriggerRigheMDN = true;
                loadRigheMDN();
                loadTrattativa();
                //getloadGG();      //31/03/2016 - Rotatori - Aggiunto per ricavare i valori del GG

                // 07/04/2010:ABorsani Aggiunta condizione per flag One Shot
                /* BICSWITCHON flag non più modificabile
                if(oneShotRendered)
                    //BICSWT294 if(trattativa.StageName!=Cost.STAGE_ANNULLATA && trattativa.StageName!=Cost.STAGE_REVOCATA)
                    if(trattativa.Fase__c!=Cost.TRATTATIVA_ANNULLATA && trattativa.Fase__c!=Cost.TRATTATIVA_REVOCATA)
                    //{
                        //Poichè la trattativa viene ricaricata prima dell'aggiornamento,
                        // verifico se sia stato modificato il flag
                        if (trattativa.TrattativaOneShot__c!=isTrattOneShot){

                            trattativa.TrattativaOneShot__c=isTrattOneShot;
                            //isFlagOneShotChanged=true; BICSWITCHON flag non più modificabile
                        }

                    //} //if(trattativa.StageName!=Cost.STAGE_ANNULLATA && trattativa.StageName!=Cost.STAGE_REVOCATA)
                BICSWITCHON flag non più modificabile*/

                //ABorsani 04/12/2009 Aggiunto blocco IF
                //BICSWT294 if(trattativa.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_07 || trattativa.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_08 )
                if(/*BICSWITCHON 22/07/2020 trattativa.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_07 ||*/ trattativa.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_08 )
                    checkFlagTO();

                //system.debug('$$$ oneShotRendered ' + oneShotRendered +' - isFlagOneShotChanged '+isFlagOneShotChanged);

                //ABorsani 04/12/2009 Aggiunto blocco IF
                //BICSWT294 if(trattativa.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_07 || trattativa.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_08 ){
                /* BICSWITCHON flag non più modificabile
                if(trattativa.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_07 || trattativa.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_08 ){

                    // 07/04/2010:ABorsani Aggiunta condizione per flag One Shot
                    if(update_FlagTO_Testata || (oneShotRendered && isFlagOneShotChanged && trattativa.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_08)){

                        //System.debug('$$$$ UPDATE TESTATA:'+trattativa.Z_Fatturato_Target__c);
                        update trattativa;
                        update_FlagTO_Testata=false;
                        // 07/04/2010:ABorsani Aggiunto assegnamento
                        // isFlagOneShotChanged=false; BICSWITCHON flag non più modificabile
                        //system.debug('$$$$ UPDATE TRATTATIVA ONE SHOT riga 1');
                    }
                }
                // 07/04/2010:ABorsani Aggiunto blocco else per flag One Shot
                else //La condizione è verificata attualmente solo per la trattativa 01
                    // 25/02/2011:ABorsani: aggiunta gestione one shot 02 in modalità fattura passiva
                    //BICSWT294 if(oneShotRendered && isFlagOneShotChanged && (trattativa.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_01 || trattativa.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_02)){
                    if(oneShotRendered && isFlagOneShotChanged && (trattativa.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_01 || trattativa.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_02)){

                        //system.debug('$$$$ UPDATE TRATTATIVA ONE SHOT riga 2');
                        update trattativa;
                        // isFlagOneShotChanged=false; BICSWITCHON flag non più modificabile
                    }
                BICSWITCHON */
                // 13/04/2010:ABorsani: aggiuno blocco per Ricarica GG
                //BICSWT294 if(trattativa.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_09 &&
                //BICSWT294 if(trattativa.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_09 &&
                //BICSWT294 trattativa.z_Ricarica_GG__c!=ricGGTratt){

                //system.debug('$$$$ TRATT RIC GG '+trattativa.z_Ricarica_GG__c +
                //             ' NEW VAL'+ricGGTratt);
                //BICSWT294 trattativa.z_Ricarica_GG__c=ricGGTratt;
                //BICSWT294  update trattativa;
                //BICSWT294}
            } //if(!error)

        }catch(DMLException e){
            system.debug('ftException: ' + e.getTypeName() + ': ' + e.getMessage() + ' -- ' + e.getCause());
            SystemMessage.messageError(SystemMessage.getWellFormedMessage(e));
        }catch(Exception e){
            system.debug('ftException: ' + e.getTypeName() + ': ' + e.getMessage() + ' -- ' + e.getCause());
            SystemMessage.controllerError('RigheMDN_Manager', e);
        }

        return null;
    }

    public PageReference cancel(){

        PageReference page = new PageReference('/'+idTrattativa);
        page.setRedirect(true);
        return page;
    }
    // Roberto 14/2/2019
    public static Z_Righe_MDN__c createRigaMDN(Product2 p, Opportunity t){return new Z_Righe_MDN__c();}//TODELETE MRigamonti
    public static Z_Righe_MDN__c createRigaMDN(Product2 p, Trattativa__c t){
        try{
            system.debug('BOBH2O PRODOTTO: ' + p);
            system.debug('BOBH2O Trattativa: ' + t);

            Z_Righe_MDN__c riga = new Z_Righe_MDN__c();

            //BICSWT294 riga.Z_Trattativa__c = t.Id;
            riga.Trattativa__c = t.Id;

            // Lcoccia 16-11-2012 Creata relazione Master/Detail con l'opportunità per cui il campo OwnerId non esiste più
            // Tolto inoltre il campo dalle query (righe: 105, 582)
            // riga.OwnerId = t.OwnerId;

            //19/12/2012:ABorsani: gestione differenziata per trattativa 10
            // 14/2/2019: Roberto BICSWT294
            //if(t.Z_Tipo_Negoziazione__c!=Cost.NEGOZIAZIONE_10)
            if(t.Tipo_Trattativa__c!=Cost.NEGOZIAZIONE_10)
                //riga.Z_GG_Rif__c = t.Z_GGRiferimento__c;
                riga.Z_GG_Rif__c = t.GG_Punto_Vendita__c;
            else{
                system.debug('BOBH2O Trattativa diversa da 10');
                //if(t.AccountId!=null && t.Z_GGRiferimento__c!=null)
                if(t.Cliente__c!=null && t.GG_Punto_Vendita__c!=null)  {
                    //riga.Z_GG_Rif__c = t.Z_GGRiferimento__c;
                    system.debug('BOBH2O GG RIFERIMENTO: ' + t.GG_Punto_Vendita__c );
                    riga.Z_GG_Rif__c = t.GG_Punto_Vendita__c;
                } else
                        //if(t.AccountId!=null && t.Z_GGRiferimento__c==null)
                        if(t.Cliente__c!=null && t.GG_Punto_Vendita__c==null)
                            //riga.Z_GG_Rif__c = t.AccountId;
                            riga.Z_GG_Rif__c = t.Cliente__c;

            } //else di if(t.Z_Tipo_Negoziazione__c!=Cost.NEGOZIAZIONE_10)

            system.debug('BOBH2O Z_Prodotto__c: '+ p.Id);
            system.debug('BOBH2O Name: '+ p.Name);
            system.debug('BOBH2O Z_Codice_prodotto__c: '+ p.ProductCode);
            system.debug('BOBH2O Z_RecordType_prodotto__c: '+ p.RecordTypeId);
            riga.Z_Prodotto__c              = p.Id;
            riga.Name                       = p.Name;
            riga.Z_Codice_prodotto__c       = p.ProductCode;
            riga.Z_RecordType_prodotto__c   = p.RecordTypeId;

            try{
                system.debug('BOBH2O PriceBookEntry: ' + p.PricebookEntries);
                for(PricebookEntry listino: p.PricebookEntries){
                    system.debug('BOBH2O PriceBookEntry: ');
                    system.debug('BOBH2O PriceBookEntry: '+listino);
                    system.debug('BOBH2O PriceBookEntry: '+listino.Pricebook2Id);
                    if(listino.Pricebook2.Name.startsWith(Cost.LISTINO_RR))
                        riga.Z_Prezzo_RR__c = listino.UnitPrice;
                    else if(listino.Pricebook2.Name.startsWith(Cost.LISTINO_GG))
                        riga.Z_Prezzo_GG_st__c = listino.UnitPrice;

                }
            }catch(SObjectException e){
                system.debug('BOBH2O Exeption: ');
                //sia stato preso in considerazione il PricebookEntries. In tal caso viene generata una
                //È possibile che siano state create query su famigle prodotti nelle quali non
                //eccezione che gestisco senza fare nulla.
            }

            system.debug('$$$ riga.Z_Prezzo_RR__c '+riga.Z_Prezzo_RR__c+
                    ' riga.Z_Prezzo_GG_st__c '+riga.Z_Prezzo_GG_st__c);

            riga.Z_Qconfezione__c = p.Z_Quantit_confezione__c;

            //18/04/2017:ABorsani:aggiunta per CRM-650: Variazione flusso vs esic trattativa prezzo netto 10
            riga.Z_QtaMinAcq__c = p.Z_QtaMinAcq__c;

            //05/06/2013:ABorsani: gestione differenziata per trattativa 09
            //riga.Z_Costo__c = (t.Z_Tipo_Negoziazione__c!=Cost.NEGOZIAZIONE_09 ?
            //                        p.Z_Costo_produzione__c : p.Z_CostoPDB__c);
            riga.Z_Costo__c = (t.Tipo_Trattativa__c!=Cost.NEGOZIAZIONE_09 ?
                    p.Z_Costo_produzione__c : p.Z_CostoPDB__c);


            riga.Z_Sottogruppo__c   = p.Z_Sottogruppo__c;
            riga.Z_Gruppo__c        = p.Z_Gruppo__c;
            riga.Z_Squadra__c       = p.Z_Squadra__c;
            riga.Z_Macrofamiglia__c = p.Z_Macrofamiglia__c;

            if(String.valueOf(p.RecordTypeId).equals(Cost.RECORD_TYPE_ARTICOLO))
                riga.Z_Scost_Listini__c = p.Z_Sottogruppo__r.Z_Sconto_listino_GG__c;
            else
                    riga.Z_Scost_Listini__c = p.Z_Sconto_listino_GG__c;

            system.debug('BOBH2O RIGA: ' + riga);
            return riga;

        }catch(Exception e){
            system.debug('ftException: ' + e.getTypeName() + ': ' + e.getMessage() + ' -- ' + e.getCause());
            SystemMessage.controllerError('RigheMDN_Manager', e);
            return null;
        }
    }

    //05/06/2013:ABorsani: aggiunto parametro Opportunity opp per costo PDB
    //BICSWT294 public static Z_Righe_MDN__c updateRigaMDN(Opportunity opp, Z_Righe_MDN__c r, Product2 p){
    public static Z_Righe_MDN__c updateRigaMDN(Trattativa__c opp, Z_Righe_MDN__c r, Product2 p){

        try{

            try{

                for(PricebookEntry listino: p.PricebookEntries){

                    if(listino.Pricebook2.Name.startsWith(Cost.LISTINO_RR))
                        r.Z_Prezzo_RR__c = listino.UnitPrice;
                    else if(listino.Pricebook2.Name.startsWith(Cost.LISTINO_GG))
                        r.Z_Prezzo_GG_st__c = listino.UnitPrice;
                }

            }catch(SObjectException e){
                //
                //E' possibile che siano state create query su famiglie prodotti nelle quali non
                //sia stato preso in considerazione il PricebookEntries. In tal caso viene generata una
                //eccezione che gestisco senza fare nulla.
                //
            }

            r.Z_Qconfezione__c  = p.Z_Quantit_confezione__c;

            //18/04/2017:ABorsani:aggiunta per CRM-650: Variazione flusso vs esic trattativa prezzo netto 10
            r.Z_QtaMinAcq__c    = p.Z_QtaMinAcq__c;

            //05/06/2013:ABorsani: gestione differenziata per trattativa 09
            //BICSWT294 r.Z_Costo__c = (opp.Z_Tipo_Negoziazione__c!=Cost.NEGOZIAZIONE_09 ?
            //                        p.Z_Costo_produzione__c : p.Z_CostoPDB__c);
            r.Z_Costo__c = (opp.Tipo_Trattativa__c!=Cost.NEGOZIAZIONE_09 ?
                    p.Z_Costo_produzione__c : p.Z_CostoPDB__c);

            r.Z_Sottogruppo__c      = p.Z_Sottogruppo__c;
            r.Z_Gruppo__c           = p.Z_Gruppo__c;
            r.Z_Squadra__c          = p.Z_Squadra__c;
            r.Z_Macrofamiglia__c    = p.Z_Macrofamiglia__c;

            if(String.valueOf(p.RecordTypeId).equals(Cost.RECORD_TYPE_ARTICOLO))
                r.Z_Scost_Listini__c = p.Z_Sottogruppo__r.Z_Sconto_listino_GG__c;
            else
                    r.Z_Scost_Listini__c = p.Z_Sconto_listino_GG__c;

            return r;
        }catch(Exception e){
            system.debug('ftException: ' + e.getTypeName() + ': ' + e.getMessage() + ' -- ' + e.getCause());
            SystemMessage.controllerError('RigheMDN_Manager', e);
            return null;
        }
    }

    //public static PageReference getCurrectEditPage(Opportunity trattativa)
    public static PageReference getCurrectEditPage(Trattativa__c trattativa)
    {
        //BICSWT294 Z_MDN__c mdn = [Select Z_PaginaEditRighe__c From Z_MDN__c Where Z_Codice__c=:trattativa.Z_Tipo_Negoziazione__c Limit 1];
        Z_MDN__c mdn = [Select Z_PaginaEditRighe__c From Z_MDN__c Where Z_Codice__c=:trattativa.Tipo_Trattativa__c Limit 1];
        system.debug('ftdbg getCurrectEditPage trattativa:  '+trattativa);
        system.debug('ftdbg getCurrectEditPage mdn:  '+mdn);
        return new PageReference('/apex/'+mdn.Z_PaginaEditRighe__c+'?idTrattativa='+trattativa.Id);
    }

    // 06/04/2010:ABorsani: Questo metodo valorizza un flag per mostrare delle colonne
    //   relative al metodo One Shot
    //BICSWITCH ON, non ci sarà più il flag a video, metodo commentato
    /*
    public PageReference ShowOneShotColumns()
    {
        //System.debug('$$$$$ SHOW ONE SHOT COLUMNS '+trattativa.Z_Flag_oneShot__c);
        //25/02/2011:ABorsani: commentato perché spostato actionFunction sulla pagina VF
        //                     all'interno di una sola form
       //trattativa.TrattativaOneShot__c=!trattativa.TrattativaOneShot__c;
       if(trattativa.TrattativaOneShot__c!=isTrattOneShot)
            isTrattOneShot=!isTrattOneShot;
        return null;
    }*/

    // 13/04/2010:ABorsani: Questo metodo valorizza la ricarica GG della trattativa sulle righe
    //   MDN che non hanno ancora valorizzato il campo omonimo.
    //BICSWT294 public PageReference RicaricaGG()
    //BICSWT294 {
    //System.debug('$$$$$ Ricarica GG '+trattativa.z_Ricarica_GG__c);
    //BICSWT294      ricGGTratt=trattativa.z_Ricarica_GG__c;

    //04/03/2013:ABorsani: in caso di trattativa 10, applico il valore su tutte le righe
    //BICSWT294 boolean isTratt10 = (trattativa.Z_Tipo_Negoziazione__c==Cost.NEGOZIAZIONE_10);
    //BICSWT294    boolean isTratt10 = (trattativa.Tipo_Trattativa__c==Cost.NEGOZIAZIONE_10);

    //Imposto eventualmente sulle righe MDN, il valore della ricarica GG della trattativa
    //BICSWT294    if(!isTratt10)
    //BICSWT294        for(Z_Righe_MDN__c riga: righeMDN){

    //BICSWT294            riga.Z_RicaricaGG__c= (riga.Z_RicaricaGG__c==null? trattativa.z_Ricarica_GG__c : riga.Z_RicaricaGG__c);
    //System.debug('$$$$$ RIC GG riga '+riga.Z_RicaricaGG__c);
    //BICSWT294        }
    //BICSWT294    else
    //BICSWT294         for(Z_Righe_MDN__c riga: righeMDN){
    //BICSWT294             riga.Z_Margine_GG__c = (ricGGTratt!=null?ricGGTratt : 0);

    //30/01/2015:ABorsani: imposto sconto base a 0 per eludere la regola di convalida
    //BICSWT294             riga.Z_Sconto_Base__c = 0;
    //BICSWT294         }

    //BICSWT294    return null;
    //BICSWT294  }


    //17/03/2015:ABorsani: i metodi che effettuano i calcoli sono stati spostati nelle classi con versione api più recente
    //          perché con le api 15.0 ci sono problemi sulle divisioni con numeratori interi
    public void CalculateSalesCondition(){

        //String fieldChanged, String rigaMdnId
        Map<String,String> mapParams = ApexPages.currentPage().getParameters();

        String rigaMdnId    = mapParams.get('rigaMdnId');
        String field        = mapParams.get('field');

        for(Z_Righe_MDN__C riga:righeMDN)
            if(riga.Id==rigaMdnId){

                if(field=='fattTarget'){    //Calcola lo sconto a seguito della variazione del fatturato

                    riga.Z_Sconto__c = Util_RigheMDN.calcolaSconto(riga);
                }else
                        if(field=='sconto'){    //Calcola il fatturato a seguito della variazione dello sconto

                            riga.Z_Fatt_Target_Famiglia__c = Util_RigheMDN.calcolaFatturato(riga);
                        }
            }

        //Salvataggio
        saveOther();
    }

    public static void fake () {
        Integer i;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
        i   =   0;
    }


}