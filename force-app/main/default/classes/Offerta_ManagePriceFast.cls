/**
*   Autore:         Andrea Borsani
*   Data creazione: 11/06/2013
*   Descrizione:    Pagina di definizione prezzi che non mostra l'elenco materiale
*                   affinché non si verifichi l'eccezione della dimensione del view state.
*
***/
public with sharing class Offerta_ManagePriceFast {
    public Boolean refreshPage { get; set; }
    public CustOff                      offerta             {get; set;}
    public List<CustGrpOff>             gruppi              {get; set;}

    public List<Util_OffertaManageCalcoli.CustGrpComm>  listGrpComm {get; set;}
    public UserPermission__c            userPermission      {get; set;}
    public transient Schema.FieldSet    fsGrp               {get; set;}

    public List<Schema.FieldSetMember>  fsGrpMemb           {get; set;}
    public List<String> listLabel                           {get; set;}

	public List<String> 				listFieldName		{get; set;}


    public boolean manageMargine                            {get; set;}
    public Z_VisibilitaCampiPrevSistema__c  fieldVisible    {get; set;}

    public Map<String, boolean> mapProdFamilyEditable        {get; set;}
    public Decimal             margineOff                    {get; set;}

    Set<String> setProdFamiliesEditable;

    public String               selectedVal         {get; set;}
    public List<SelectOption>   listSelOpt          {get; set;}

    //Utilizzata per propagare il prezzo in base al margine o al prezzo
    public String               selectedPropVal     {get; set;}
    public List<SelectOption>   listSelOptProp      {get; set;}

    public Enum PriceProp   {Sconto, Margine}

    public boolean              isActivePrezzo     {get; set;}
    public boolean              isActiveSconto     {get; set;}
    public boolean              isActiveMargine    {get; set;}

    public Id                   selGrpId           {get; set;}

    public Enum Propagazione   {Prezzo, Sconto, Margine}
    String idOfferta;

    integer scaleSconto         = Util_OffertaManageCalcoli.getScontoScale();
    integer scaleMargine        = Util_OffertaManageCalcoli.getMargineScale();
    integer scaleQuantity       = Z_RigaOfferta__c.Z_Quantity__c.getDescribe().getScale();
    integer scalePrVend         = Util_OffertaManageCalcoli.getPrVenditaScale();
    integer scalePrList         = Z_RigaOfferta__c.Z_PrezzoListino__c.getDescribe().getScale();
    integer scalePrListFisso    = Z_RigaOfferta__c.Z_PrezzoListinoFisso__c.getDescribe().getScale();
    integer scalePrUnitVar      = Z_RigaOfferta__c.Z_PrezzoUnitarioVariabile__c.getDescribe().getScale();
    integer scaleMargMedGG      = Util_OffertaManageCalcoli.getMargMedGGScale();

    public static final String fieldPrezzo      = sObjectType.Z_Gruppo_offerta__c.Fields.Z_TotaleVendita__c.getName();
    public static final String fieldSconto      = sObjectType.Z_Gruppo_offerta__c.Fields.Z_Sconto__c.getName();
    public static final String fieldMargine     = sObjectType.Z_Gruppo_offerta__c.Fields.Z_Margine__c.getName();
    String fieldPrezzoList  = sObjectType.Z_Gruppo_offerta__c.Fields.Z_TotaleListino__c.getName();
    String fieldPrezzoRR    = sObjectType.Z_Gruppo_offerta__c.Fields.Z_TotaleVendita__c.getName();
    String fieldPrezzoGG    = sObjectType.Z_Gruppo_offerta__c.Fields.Z_TotaleGG__c.getName();

    public Z_FakeObject__c  fakeObjTotVend      {get; set;}
    public Z_FakeObject__c  fakeObjMargine      {get; set;}
    public Z_FakeObject__c  fakeObjSconto       {get; set;}
    public Z_FakeObject__c  fakeObjCostoManQMC  {get; set;}
    public Z_FakeObject__c  fakeObjMargGG       {get; set;}

    public Boolean showManodopera               {get; set;}
    public Boolean isValidOff                   {get; set;}
    public String fsName                        {get; set;}
    public Boolean isApplicaValore              {get; set;}

    ApexPages.Standardsetcontroller groupListSSC {get; set;}

    //25/01/2018:ABorsani:aggiunto per CRM-940:rendere batch i processi di Definizione Prezzi e Componi per stampa preventivo
    public boolean need2runBatch                {get; set;}


    /*LaTrap: adeguamento righe*/
    public List<FormuleQuadro__c> fakeRowsList {get; set;}
    public List<FormuleQuadro__c> fakeRowsListPagin {get; set;}
    public	List<SelectOption>	fakeRowListForn			{get; set;}
    public String fildestLabel {get; set;}
    public Boolean marginSetted {get; set;}
    public Boolean scontoSetted {get; set;}
    public List<Z_RigaOfferta__c> listRigaOff {get;set;}
    /*LaTrap: adeguamento righe*/

    //

    /**
     * Constructor method
     * @param  stdCtrl [description]
     * @return         [description]
     */




    public Offerta_ManagePriceFast(ApexPages.StandardController stdCtrl) {
        this.page = 1;
        System.debug('Offerta_ManagePriceFast.constructor(): start');

        try {

            //25/01/2018:ABorsani:aggiunto per CRM-940:rendere batch i processi di Definizione Prezzi e Componi per stampa preventivo
            refreshPage = false;
            need2runBatch       = false;
            //
            marginSetted       = false;
            scontoSetted       = false;
            isValidOff          = true;
            idOfferta           = stdCtrl.getId();
            System.debug('stdCtrl.getId() ' + stdCtrl.getId());
            userPermission      = UserPermission__c.getInstance();
            fieldVisible        = new Z_VisibilitaCampiPrevSistema__c();
            manageMargine       = false;
            isApplicaValore     = false;

            fakeObjTotVend      = new Z_FakeObject__c();
            fakeObjSconto       = new Z_FakeObject__c();
            fakeObjMargine      = new Z_FakeObject__c();
            fakeObjCostoManQMC  = new Z_FakeObject__c();
            fakeObjMargGG       = new Z_FakeObject__c();

            listSelOpt = new List<SelectOption>();
            listSelOpt.add(new SelectOption(fieldPrezzo, Propagazione.Prezzo.Name().trim()));
            listSelOpt.add(new SelectOption(fieldSconto, Propagazione.Sconto.Name().trim()));
            listSelOpt.add(new SelectOption(fieldMargine, Propagazione.Margine.Name().trim()));

            isActivePrezzo  = false;
            isActiveSconto  = false;
            isActiveMargine = true;

            listSelOptProp = new List<SelectOption>();
            //15/12/2020:fpini: Modifiche per 00042197, prevenzione errore view state
            listRigaOff = new List<Z_RigaOfferta__c>();
            /*listRigaOff = [select Id, Z_MargineMedioGG__c, Z_PrezzoGG__c, Z_Margine__c, Z_PrezzoVendita__c,
                                                   Z_PrezzoListino__c, Z_GruppOfferta__c, Z_GruppOfferta__r.Z_Margine__c
                                            from Z_RigaOfferta__c
                                            where Z_Offerta__c = :idOfferta
                                            for update];*/
            loadOffertaGrpRighe();



        } catch (Exception e) {

            isValidOff = false;
            system.debug('DebugFt thisIsError 2 ' + e.getStackTraceString());
            SystemMessage.messageError( e.getStackTraceString());
        }

        //Select as default Margine section
        selectedVal = SObjectType.Z_Gruppo_offerta__c.Fields.Z_Margine__c.getName();

        System.debug('Offerta_ManagePriceFast.constructor(): done');
    }

    public List<FormuleQuadro__c> calcolaFakeRowsList(List<FormuleQuadro__c> fakeRowsList,String aggiorna){
        System.Debug('LaTrap START calcolaFakeRowsList');

        Offerta__c offertaCS = Offerta__c.getInstance();
        for(FormuleQuadro__c sR : fakeRowsList ){
            System.Debug('marginDebug LaTrap calcolaFakeRowsList sR before recalculate 1 ' + sR);
            sR.recalculateFormulas();
            System.Debug('marginDebug LaTrap calcolaFakeRowsList sR before recalculate 2 ' + sR);
            if(aggiorna=='margine'){
                sR.ScontoRR__c = sR.ScontoMArgine__c;
            } else if (aggiorna=='prezzo'){
                sR.ScontoRR__c = sR.ScontoPrezzo__c;
            }

            sR.recalculateFormulas();
            if (aggiorna!='prezzo'){
                sR.PrezzoNettoIQ_Input__c = sR.PrezzoNettoIQ__c;

            }
            sR.MargineBT_Input__c = sR.MargineBT__c;
            sR.recalculateFormulas();
            System.Debug('marginDebug LaTrap calcolaFakeRowsList sR after recalculate ' + sR);
        }
        return fakeRowsList;
    }
    public List<FormuleQuadro__c> popolaFakeRowsList(List<Z_Gruppo_offerta__c> gruppoOffertaList){
        System.Debug('LaTrap START popolaFakeRowsList');
        List<FormuleQuadro__c> returnList = new  List<FormuleQuadro__c>();
        for(Z_Gruppo_offerta__c gO : gruppoOffertaList){
            System.Debug('LaTrap gO ' + gO);
            FormuleQuadro__c sR = new FormuleQuadro__c();

                sR.RowId__c = gO.Id;
                sR.Name = gO.Name;
                sR.CostoMatConsumo__c = emptyReturnZero(gO.Z_CostoMatConsumo__c);
                sR.ValoreACQExtra__c = emptyReturnZero(gO.Z_ValoreACQExtra__c);
                sR.OrdineStampa__c = gO.OrdineStampa__c;
                //if(fildestLabel==Cost.RP_SISTEMA_QUADRI){
                sR.CostoNONBT__c = emptyReturnZero(gO.Z_TotaleCostoNONBT__c);
                sR.ListinoRR__c = fildestLabel==Cost.RP_SISTEMA_QUADRI?gO.Z_TotaleListinoNOQMC__c:gO.Z_TotaleListino__c; //edm
                sR.CostoPRI__c = gO.Z_TotaleCostoPRI__c;
                sR.MargineGG__c = gO.Z_MargineMedioGG2__c;
                sR.Quantita__c = gO.Z_Quantita__c;
                sR.RicaricaQDR__c = gO.Z_RicaricaQDR__c;
                sR.CostoManodopera__c = gO.Z_MaxCostoManodoperaSTC__c; //daForm
                //}

                sR.PrezzoAcqFornitore__c = gO.Z_PrezzoAcqForn__c;//MRicotta BICSWT-976
                sR.QMC__c = gO.Z_QuadroMontatoCablato__c;
                sR.OreMDOExtra__c = gO.Z_OreMDOExtra__c;
                sR.TempoMontaggio__c = gO.Z_Tempo_Montaggio__c;
                sR.CostoTrasporto__c = emptyReturnZero(gO.Z_CostoTrasporto__c);
                sR.QDR__c = gO.Z_QDR__c;
                sR.ScontoRR__c = gO.Z_Sconto__c;
                sR.Fornitore__c = gO.Z_Fornitore__c;
                sR.MargineBT_Input__c = gO.Z_Margine__c;
                sR.TotaleCostoPDB__c = gO.Z_TotaleCostoPDB__c;
                sR.TotaleCostoPDBGroup__c = gO.Z_TotaleCostoPDBGroup__c;
                System.Debug('LaTrap fakeRow before recalculateFormulas ' + sR);
                sR.recalculateFormulas();
                sR.PrezzoNettoIQ_Input__c = sR.PrezzoNettoIQ__c; //daForm //edm
                System.Debug('LaTrap fakeRow after recalculateFormulas ' + sR);
                returnList.add(sR);

       }
        System.Debug('LaTrap END popolaFakeRowsList');
        return returnList;
     }

    /**
     * Method to update Margine on RigheOfferta
     *
     * @return void
     */
     public void propagaValorePrezzo() {
        propagaValore();
     }


    public void propagaValore() {
        System.debug('Offerta_ManagePriceFast.propagaValore: start()');

        Decimal value;

        isApplicaValore = false;

        if (isActiveMargine) {

            isApplicaValore = true;

            System.debug('Offerta_ManagePriceFast.propagaValore(): isActiveMargine');
            system.debug('marginDebug 1 ' + fakeObjMargine.Z_Perc3Int2Dec__c);
            value = fakeObjMargine.Z_Perc3Int2Dec__c != null ? fakeObjMargine.Z_Perc3Int2Dec__c : 0;

            if (value.scale() > scaleMargine) {
                value = value.setScale(scaleMargine, RoundingMode.HALF_UP);
            }



            value /= 100;

            system.debug('marginDebug 2 ' + value);
            AggiornaRigheOffMargine(value);

        } else if (isActiveSconto) {

            isApplicaValore = true;
            System.debug('Offerta_ManagePriceFast.propagaValore(): isActiveSconto');



            value = fakeObjSconto.Z_Perc3Int2Dec__c != null ? fakeObjSconto.Z_Perc3Int2Dec__c : 0;

            if (value.scale() > scaleSconto) {
                value = value.setScale(scaleSconto, RoundingMode.HALF_UP);
            }
            System.debug('Offerta_ManagePriceFast::propagaValore::value' + value);
            value /= 100;
            AggiornaRigheOffSconto(value);

        } else {

            isApplicaValore = true;
            System.debug('Offerta_ManagePriceFast.propagaValore(): isActivePrezzo');

            value = fakeObjTotVend.Z_Num14Int4Dec__c != null ? fakeObjTotVend.Z_Num14Int4Dec__c : 0;

            if (value.scale() > scalePrVend) {
                value = value.setScale(scalePrVend, RoundingMode.HALF_UP);
            }

            AggiornaRigheOffPrezzo(value);
        }


        marginSetted = false;
        scontoSetted = false;
        System.debug('margindebug gruppi ' + gruppi);
        System.debug('Offerta_ManagePriceFast.propagaValore: done()');
    }

    /**
     * Update RigheOfferta by Prezzo option selected
     * @param price [description]
     */
    public void AggiornaRigheOffPrezzo(Decimal price) {
        System.debug('Offerta_ManagePriceFast.AggiornaRigheOffPrezzo: start()');
        system.debug('AggiornaRigheOffPrezzo price '+ price);
        //Iterate over Gruppi List wrapper and update value


        for (CustGrpOff cgo : gruppi) {
            for(FormuleQuadro__c sR : fakeRowsList){

                if(cgo.grpOff.Id==sR.RowId__c){
                     cgo.fakeObjTotVend.Z_Num14Int4Dec__c = sR.PrezzoNettoIQ_Input__c;
                 }

             }
        }




        //Update list
        calcola('prezzo');

        System.debug('Offerta_ManagePriceFast.AggiornaRigheOffPrezzo: done()');
    }

    /**
     * Update RigheOfferta by Sconto option selected
     * @param disc [description]
     */
    public void AggiornaRigheOffSconto(Decimal disc) {
        System.debug('Offerta_ManagePriceFast.AggiornaRigheOffSconto: start()');
        System.debug('Offerta_ManagePriceFast.AggiornaRigheOffSconto: scontoSetted ' + scontoSetted);

        if(!scontoSetted){
            //Iterate over Gruppi List wrapper and update value
            for (CustGrpOff cgo : gruppi) {
                cgo.fakeObjSconto.Z_Perc3Int2Dec__c = disc * 100;
            }

            for (FormuleQuadro__c fR : fakeRowsList) {
                fR.ScontoRR__c = disc * 100;
                //cgo.grpOff.Z_MargineTrasf__c = margine * 100;
            }
            //Update list
        }


        calcola('sconto');

        System.debug('Offerta_ManagePriceFast.AggiornaRigheOffSconto: done()');
    }

    /**
     * Update RigheOfferta by Margine option selected
     * @param margine [description]
     */
    public void AggiornaRigheOffMargine(Decimal margine) {
        System.debug('Offerta_ManagePriceFast.AggiornaRigheOffMargine: start()');

        //Boolean isVenditaDiretta = Util_OffertaManageCalcoli.isVendDiretta(offerta.off);  /*Dario Buitta 2023-09-08 Pulizia

        //Iterate over Gruppi List wrapper and update value
        if(!marginSetted){
            for (CustGrpOff cgo : gruppi) {
                cgo.fakeObjMargine.Z_Perc3Int2Dec__c = margine * 100;

                //cgo.grpOff.Z_MargineTrasf__c = margine * 100;
            }

            for (FormuleQuadro__c fR : fakeRowsList) {
                fR.MargineBT_Input__c = margine * 100;
                //cgo.grpOff.Z_MargineTrasf__c = margine * 100;
            }
        }


        calcola('margine');
        //Update list
        //loadOffertaGrpRighe();

        System.debug('Offerta_ManagePriceFast.AggiornaRigheOffMargine: done()');
    }

    //20/12/2017:ABorsani:creato metodo per uniformare individuazione fieldSet
    public static FieldSet detectFieldSetQuadri(FieldSet fieldSetOffer, Z_Offerta__c off){



        return (fieldSetOffer.getLabel() == Cost.RP_SISTEMA_QUADRI && !off.ZNuovaV__c)?
                    Schema.SObjectType.Z_Gruppo_offerta__c.fieldSets.getMap().get(Cost.API_NAME_FIELDSET_PRICE_QUADRI_OLD):
                    fieldSetOffer;
    }

    //15/12/2020:fpini: Modifiche per 00042197, prevenzione errore view state
    public void loadListRigaOff() {
        listRigaOff = [
                SELECT Id, Z_MargineMedioGG__c, Z_PrezzoGG__c, Z_Margine__c, Z_PrezzoVendita__c,
                Z_PrezzoListino__c, Z_GruppOfferta__c, Z_GruppOfferta__r.Z_Margine__c, Z_GruppOfferta__r.Z_QuadroMontatoCablato__c
                FROM Z_RigaOfferta__c
                WHERE Z_Offerta__c = :idOfferta
                FOR UPDATE
        ];
    }

    /**
     * Load Offerta Gruppo Righe method
     */
    public void loadOffertaGrpRighe() {
        System.debug('Offerta_ManagePriceFast.loadOffertaGrpRighe(): start');

        //List<Z_Offerta__c> voff = (List<Z_Offerta__c>) UtilsSObject.getObjectListById('Z_Offerta__c', new Set<String>{ idOfferta },
        //                                               new Set<String>{'Z_Richiesta_Preventivo__r.Z_VenditaDiretta__c'});

        List<Z_Offerta__c> voff = [select id, Z_Tipo__c, ZNuovaV__c
        							from Z_Offerta__c
        							where id=:idOfferta];

        String fieldSetName;
        Schema.FieldSet fieldSetOffer;

        if (!vOff.isEmpty()) {

            Offerta__c offCS = Offerta__c.getInstance();

            fieldSetName = offCS.PrefixFieldsetManagePrice__c + vOff[0].Z_Tipo__c;

            if(vOff[0].Z_Tipo__c=='EDM Italia' || vOff[0].Z_Tipo__c=='Media Tensione' || vOff[0].Z_Tipo__c=='Zucchini Italia'){
                fildestLabel = 'EDM/MT/ZI';
            } else if(vOff[0].Z_Tipo__c=='Sistemi Terziari' || vOff[0].Z_Tipo__c=='Integrazione terze parti'){
                fildestLabel = 'ST/I3P';
            } else {
                fildestLabel = vOff[0].Z_Tipo__c;
            }
            /*
            edmitalia /  mediatensione / zucchini italia
            sistemi terziari / inegrazione terze parti
            quadri
            estero
            ceb
            my home
            */

            //Verifico la presenza di fieldSet sull'offerta
            List<Schema.FieldSet> listFs = Z_Offerta__c.SObjectType.getDescribe().FieldSets.getMap().values();
            system.debug('LaTrap fieldSetName ' + fieldSetName);
            for (Schema.FieldSet fs : listFs){

                //Manage Quadri NEW/OLD fieldset
                if(fs.getLabel() == fieldSetName){

                    fieldSetOffer = fs;
                    break;
                }
            }

            //20/12/2017:ABorsani: uniformazione logica
            //if(fieldSetOffer.getLabel() == Cost.RP_SISTEMA_QUADRI && !vOff[0].ZNuovaV__c){
            //    fieldSetOffer = Schema.SObjectType.Z_Gruppo_offerta__c.fieldSets.getMap().get(Cost.API_NAME_FIELDSET_PRICE_QUADRI_OLD);
            //}

            system.debug('$$$ vOff[0].ZNuovaV__c '+vOff[0].ZNuovaV__c);
            fieldSetOffer = detectFieldSetQuadri(fieldSetOffer, vOff[0]);

            /*******/
            Set<String> fieldNamesOff = new Set<String>{'Id','Name','Z_Tipo__c', 'ZNuovaV__c','Z_MargMedGGFTC__c','Z_Margine__c','Z_Sistemi__c','Z_Stato__c'};

            if(fieldSetOffer!=null){

            	for (Schema.FieldSetMember fsm : fieldSetOffer.getFields()){
                    fieldNamesOff.add(fsm.getFieldPath());
                }

            }

            Set<String> idSet = new Set<String>{idOfferta};

	        //String optFields = String.join(new List<String>(new Set<String>{'Z_Richiesta_Preventivo__r.Z_VenditaDiretta__c'}), ',');

			//Build query
            system.debug('Latrap fieldNamesOff ' + fieldNamesOff);
			String query =
			  'SELECT ' + String.join(new List<String>(fieldNamesOff), ',') + ' ' + //', ' + optFields + ' ' +  /*Dario Buitta 2023-09-08 Pulizia
			  'FROM Z_Offerta__c '+
			  'WHERE Id IN :idSet ';

			// return generic list of sobjects or typecast to expected type
			List<Z_Offerta__c> records = (List<Z_Offerta__c>) Database.query(query);

			//return records;
			//

            /*******/

            //offerta = new CustOff(vOff[0], fieldSetOffer);
            offerta = new CustOff(records[0], fieldSetOffer);

            //24/10/2013:ABorsani: aggiunta valorizzazione marginalità media GG
            fakeObjMargGG.Z_Num3Int2Dec__c = offerta.off.Z_MargMedGGFTC__c;

            checkStatoOfferta();

            List<Z_VisibilitaCampiPrevSistema__c> listVisibilita = [SELECT Z_Sistema__c, Z_Sconto__c, Z_Quantita__c, Z_PrezzoVendita__c, Z_PrezzoUnitarioVariabile__c,
                                                                            Z_PrezzoListino__c, Z_PrezzoListinoFisso__c, Z_Posizione__c, Z_NoteDim__c, Z_Margine__c,
                                                                            Z_MargineModifica__c, Z_LivelloGrpPrevSist__c, Z_DimU__c, Z_DimC__c, Z_DimB__c, Z_DimA__c,
                                                                            Z_Descrizione__c, Z_DescrTradotta__c, Z_CostoFisso__c, Z_CostoUdM__c, Z_CostoUnitarioTotale__c,
                                                                            Z_TotaleCosto__c, Z_CodProd__c, Z_PrezzoGGFisso__c , Z_PrezzoGGVar__c, Z_PrezzoGGFinale__c,
                                                                            Z_NumFinestre__c, Z_NoteFinestre__c
                                                                     FROM   Z_VisibilitaCampiPrevSistema__c
                                                                     WHERE  Z_Sistema__c INCLUDES(:offerta.off.Z_Tipo__c)];

            if (!listVisibilita.isEmpty()){
                fieldVisible = listVisibilita[0];
            }

            margineOff =  offerta.off.Z_Margine__c;

            listSelOptProp.clear();

            if (userPermission.ModificaScontoGrp__c && fieldVisible.Z_Sconto__c) {

                listSelOptProp.add(new SelectOption(PriceProp.Sconto.Name(), PriceProp.Sconto.Name()));
                selectedPropVal = PriceProp.Sconto.Name();
            }

            //Rendo visibile l'opzione di ricalcolo per margine, solo se il margine non è accessibile dalla configurazione sul preventivo
            if (userPermission.ModificaMargineGrp__c  && fieldVisible.Z_LivelloGrpPrevSist__c && !fieldVisible.Z_Margine__c) {

                listSelOptProp.add(new SelectOption(PriceProp.Margine.Name(), PriceProp.Margine.Name()));
                selectedPropVal = PriceProp.Margine.Name();
            }

        }

        //Identifico il fieldSet sui gruppi dell'offerta in base al tipo dell'offerta
        List<Schema.FieldSet> listFsGrp = Z_Gruppo_offerta__c.sObjectType.getDescribe().FieldSets.getMap().values();

        //Schema.FieldSet fsGrp;
        fieldSetName 	= offerta.off.Z_Tipo__c;
        listLabel    	= new List<String>();
        listFieldName	= new List<String>();

        //Iterate over Fieldset to build Header Column list
        for (Schema.FieldSet fs : listFsGrp){
            if (fs.getLabel() == fieldsetName) {

                //20/12/2017:ABorsani: uniformazione logica
                //if(fs.getLabel() == Cost.RP_SISTEMA_QUADRI && !offerta.off.ZNuovaV__c)
                //    fs = Schema.SObjectType.Z_Gruppo_offerta__c.fieldSets.getMap().get(Cost.API_NAME_FIELDSET_PRICE_QUADRI_OLD);
                //
                fs = detectFieldSetQuadri(fs, offerta.off);

                system.debug('$$$ vOff[0].ZNuovaV__c '+offerta.off.ZNuovaV__c);

                fsGrp = fs;
                fsName = fs.getName();

                fsGrpMemb = fs.getFields();

                Set<String> setFieldName = new Set<String>{'Id','Name','Z_TotaleListino__c',
                											'Z_QuadroMontatoCablato__c','Z_Fornitore__c','Z_OreMDOExtra__c',
                											'Z_Tempo_Montaggio__c','Z_CostoMatConsumo__c'};

                for (Schema.FieldSetMember fsm : fsGrpMemb){
                    listLabel.add(fsm.getLabel());
                    setFieldName.add(fsm.getFieldPath());
                }

				listFieldName.addAll(setFieldName);

                break;
            }
        }

        //03/12/2013:ABorsani: creato metodo per recuperare gruppi
        List<Z_Gruppo_offerta__c> tmplistGrpOff = loadGroups();

        groupListSSC = new ApexPages.Standardsetcontroller(tmplistGrpOff);

        //groupListSSC.setPageSize(8);

        groupListSSC.setPageNumber(tmpCurrPageIndex);
        tmpPageIndex = '' + tmpCurrPageIndex;

        gruppi = new List<CustGrpOff>();

        //LaTrap START nuovo codice per righe fake
        fakeRowListForn 	= listaFornitori.clone();
        SelectOption soNone;
        soNone = new SelectOption('','--Nessuno--');
        if(!listaFornitori.isEmpty())
            fakeRowListForn.add(0, soNone);
        else
            fakeRowListForn.add(soNone);


        fakeRowsList = popolaFakeRowsList(loadGroups());

        getFakeRows();

        System.debug('LaTrap: tmplistGrpOff ' +tmplistGrpOff);
        System.debug('LaTrap: fakeRowsList ' +fakeRowsList);
        //LaTrap END nuovo codice per righe fake

        loadPage();

        /*Dario Buitta 2023-08-03 Pulizia
        //Verifico la presenza del commissioning
        List<Z_ProdottoServizio__c> listProdServ = (List<Z_ProdottoServizio__c>) UtilsSObject.getObjectByNameAndField(Z_ProdottoServizio__c.class.getName(), 'Z_Offerta__c', idOfferta, new Map<String, String>());
        */

        listGrpComm = new List<Util_OffertaManageCalcoli.CustGrpComm>();

        /*Dario Buitta 2023-08-03 Pulizia
        if (!listProdServ.isEmpty()) {

            Z_Gruppo_offerta__c grpComm = new Z_Gruppo_offerta__c(Name = 'Commissioning');

            //Creo la lista che avrà un solo gruppo legato al commissioning
            listGrpComm.add(new Util_OffertaManageCalcoli.CustGrpComm(grpComm, listProdServ));

        }*/

        System.debug('Offerta_ManagePriceFast.loadOffertaGrpRighe(): done');



    }

    /**
     * Public method to load Z_Gruppo_offerta__c list on page
     * @return [description]
     */
    public List<Z_Gruppo_offerta__c> loadGroups(){

        //23/07/2018:ABorsani:soluzione alternativa per evitare di estarre tutti i campi per CRM-1111
        //return (List<Z_Gruppo_offerta__c>) UtilsQueryGruppoOfferta.getGruppoOffertaListByOffertaId(offerta.off.Id);
        Id tmpOffId = offerta.off.Id;

        Set<String> setFieldName = new Set<String>(listFieldName);
        setFieldName.add('Z_Sconto__c');
        setFieldName.add('Z_Margine__c');
        setFieldName.add('Z_QDR__c');
        setFieldName.add('Z_ValoreACQExtra__c');
        setFieldName.add('Z_CostoTrasporto__c');
        setFieldName.add('Z_MargineMedioGG__c');
        setFieldName.add('Z_PrezzoNUIQ__c');
        setFieldName.add('Z_PrezzoTrasfIQ__c');
        setFieldName.add('Z_TotaleListinoNOQMC__c');
        //

        String genericQuery = 'Name,Z_CostoACQExtraQDR__c,Z_CostoMatConsumoQDR__c,Z_CostoMatConsumo__c,Z_CostoMontaggioQMC__c,Z_CostoMontaggio__c,Z_CostoRicQDR__c,Z_CostoTrasformazioneQDR__c,Z_CostoTrasf__c,Z_CostoTrasportoQDR__c,Z_CostoTrasporto__c,Z_Fornitore__c,Z_MargineMedioGG2__c,Z_MargineMedioGG__c,Z_MargineTrasf__c,Z_Margine_QDR__c,Z_Margine__c,Z_MaxCostoManodoperaSTC__c,Z_NuovaV__c,Z_Offerta__c,Z_OreMDOExtraQDR__c,Z_OreMDOExtra__c,Z_PrezNetMatQDR__c,Z_PrezzoAcqFornitoreQDR__c,Z_PrezzoAcqForn__c,Z_PrezzoNUIQ__c,Z_PrezzoTrasfIQ__c,Z_PrezzoTrasf__c,Z_QDRDefPrezzi__c,Z_QDR__c,Z_QtaArtAcc__c,Z_QuadroMontatoCablato__c,Z_Quantita__c,Z_RicaricaQDR__c,Z_ScontoFornitoreQdr__c,Z_ScontoFornQDR__c,Z_ScontoFTC__c,Z_ScontoGG__c,Z_ScontoQdr__c,Z_ScontoTotaleGG__c,Z_ScontoTotale__c,Z_Sconto__c,Z_Tempo_Montaggio__c,Z_TotaleCostoGruppo__c,Z_TotaleCostoNONBT__c,Z_TotaleCostoPDBGroup__c,Z_TotaleCostoPDB__c,Z_TotaleCostoPRI__c,Z_TotaleCosto__c,Z_TotaleFTC__c,Z_TotaleGGFinale__c,Z_TotaleGG__c,Z_TotaleListinoGG__c,Z_TotaleListinoNOQMC__c,Z_TotaleListinoQMC__c,Z_TotaleListino__c,Z_TotalePrezzoGG__c,Z_TotalePrezzoVenditaCosto__c,Z_TotaleVendita__c,Z_Totale_costo_NON_BT_rivalutato__c,Z_Totale_GG_Commerciale__c,Z_Totale_GG_FTC__c,Z_Totale_QMC__c,Z_TotCostoTrasf__c,Z_TotNettoIQ__c,Z_TotPrezzoAcqForn__c,Z_TotProdMacrotipo__c,Z_TotQMCValAcqExtra__c,Z_TotQMC_CostoMontaggio__c,Z_TotQMC_CostoNBT_riv__c,Z_TotQMC_Costo__c,Z_TotQMC_GGCommerciale__c,Z_TotQMC_ListinoGG__c,Z_TotQMC_ListinoStandard__c,Z_TotQMC_PrezzoFTC__c,Z_TotQMC_PrezzoGG__c,Z_TotQMC_PrezzoTrasfIQ__c,Z_TotQMC_PrezzoTrasform__c,Z_TotQMC_PrezzoVendita__c,Z_TotQMC_TempoMontaggio__c,Z_TotQMC_TotaleCosto__c,Z_TotQMC_TotaleListino__c,Z_TotQuadri_NettoGG__c,Z_TotQuadri_NettoIQ__c,Z_ValoreACQExtra__c,OrdineStampa__c ';

        //Build query
		String query =
		  'SELECT ' + genericQuery+
		  			',(SELECT Id, Z_CostoManodoperaSTC__c, Z_MargineMedioGG__c '+
		  			'FROM Righe_Offerta__r '+
		  			'LIMIT 1) ' +
		  'FROM Z_Gruppo_Offerta__c '+
		  'WHERE Z_Offerta__c = :tmpOffId';

		// return generic list of sobjects or typecast to expected type
        system.debug('myQUERY ' + query);
		List<SObject> records = Database.query(query);

        return (List<Z_Gruppo_offerta__c>) records;
        //
    }

    /**
     * Method to load page
     */
    public void loadPage() {

        gruppi.clear();

        showManodopera      = false;
        gruppi = new List<CustGrpOff>();
        integer grpIndex = 0;
        Map<Id, CustGrpOff> mapIdCustGrpOff = new Map<Id, CustGrpOff>();
        CustGrpOff tmpCustGrpOff;
        SelectOption soNone;

        List<Id> listIdGrpOff = new List<Id>();

        //03/12/2013:ABorsani: modificata logica composizione pagina tabella
        //for(Z_Gruppo_offerta__c grpOff: tmplistGrpOff){


        for(Z_Gruppo_offerta__c grpOff : loadGroups()){

            tmpCustGrpOff = new CustGrpOff(grpOff, setProdFamiliesEditable, fsGrp);
            gruppi.add(tmpCustGrpOff);

            mapIdCustGrpOff.put(grpOff.Id, tmpCustGrpOff);
            //if(gruppi[grpIndex].missingCost && !offerta.missingCost)
            //  offerta.missingCost = true;

            if (grpOff.Z_QuadroMontatoCablato__c && !showManodopera)
                showManodopera = true;

            soNone = new SelectOption('','--Nessuno--');

			//17/07/2018:ABorsani:estrazione fornitori per QDR
			tmpCustGrpOff.listForn 	= listaFornitori.clone();
			if(!listaFornitori.isEmpty())
				tmpCustGrpOff.listForn.add(0, soNone);
			else
				tmpCustGrpOff.listForn.add(soNone);

			tmpCustGrpOff.selFornId	= grpOff.Z_Fornitore__c;
			tmpCustGrpOff.accForn 	= mapAccForn.get(grpOff.Z_Fornitore__c);
			tmpCustGrpOff.infoForn	= (tmpCustGrpOff.accForn!=null? titleImg(tmpCustGrpOff.accForn): null);
			system.debug('$$$ tmpCustGrpOff.selFornId '+tmpCustGrpOff.selFornId);
			//

            listIdGrpOff.add(grpOff.Id);
            grpIndex++;
        }

        manageMargine = !gruppi.isEmpty();

        //Verifico la presenza dei costi sui gruppi affinché possa consentire la modifica
        for (Z_Gruppo_offerta__c grpOff : [select Id, Z_PrezzoNUIQ__c, Z_PrezzoTrasfIQ__c, Z_TotaleListinoNOQMC__c,Z_NuovaV__c,
                                           (select Id, Z_CostoUnitarioTotale__c
                                            from Righe_Offerta__r
                                            where Z_CostoUnitarioTotale__c = null or Z_CostoUnitarioTotale__c <= 0
                                                    limit 1)
                                           from Z_Gruppo_offerta__c
                                           where id in :listIdGrpOff])
            if (mapIdCustGrpOff.containsKey(grpOff.Id)) {

                tmpCustGrpOff = mapIdCustGrpOff.get(grpOff.Id);

                if (!grpOff.Righe_Offerta__r.isEmpty()) {
                    tmpCustGrpOff.missingCost = true;

                    if (!offerta.missingCost)
                        offerta.missingCost = true;
                }

            }

        mapIdCustGrpOff.clear();
    }

    public void reLoadPage(List<Z_Gruppo_offerta__c> newGroupsList) {

        gruppi.clear();

        showManodopera      = false;
        gruppi = new List<CustGrpOff>();
        integer grpIndex = 0;
        Map<Id, CustGrpOff> mapIdCustGrpOff = new Map<Id, CustGrpOff>();
        CustGrpOff tmpCustGrpOff;
        SelectOption soNone;

        List<Id> listIdGrpOff = new List<Id>();

        //03/12/2013:ABorsani: modificata logica composizione pagina tabella
        //for(Z_Gruppo_offerta__c grpOff: tmplistGrpOff){
        for(Z_Gruppo_offerta__c grpOff : newGroupsList){

            tmpCustGrpOff = new CustGrpOff(grpOff, setProdFamiliesEditable, fsGrp);
            gruppi.add(tmpCustGrpOff);

            mapIdCustGrpOff.put(grpOff.Id, tmpCustGrpOff);
            //if(gruppi[grpIndex].missingCost && !offerta.missingCost)
            //  offerta.missingCost = true;

            if (grpOff.Z_QuadroMontatoCablato__c && !showManodopera)
                showManodopera = true;

            soNone = new SelectOption('','--Nessuno--');

			//17/07/2018:ABorsani:estrazione fornitori per QDR
			tmpCustGrpOff.listForn 	= listaFornitori.clone();
			if(!listaFornitori.isEmpty())
				tmpCustGrpOff.listForn.add(0, soNone);
			else
				tmpCustGrpOff.listForn.add(soNone);

			tmpCustGrpOff.selFornId	= grpOff.Z_Fornitore__c;
			tmpCustGrpOff.accForn 	= mapAccForn.get(grpOff.Z_Fornitore__c);
			tmpCustGrpOff.infoForn	= (tmpCustGrpOff.accForn!=null? titleImg(tmpCustGrpOff.accForn): null);
			system.debug('$$$ tmpCustGrpOff.selFornId '+tmpCustGrpOff.selFornId);
			//

            listIdGrpOff.add(grpOff.Id);
            grpIndex++;
        }

        manageMargine = !gruppi.isEmpty();

        //Verifico la presenza dei costi sui gruppi affinché possa consentire la modifica
        for (Z_Gruppo_offerta__c grpOff : newGroupsList)
            if (mapIdCustGrpOff.containsKey(grpOff.Id)) {

                tmpCustGrpOff = mapIdCustGrpOff.get(grpOff.Id);

                if (!grpOff.Righe_Offerta__r.isEmpty()) {
                    tmpCustGrpOff.missingCost = true;

                    if (!offerta.missingCost)
                        offerta.missingCost = true;
                }

            }

        mapIdCustGrpOff.clear();
    }


    //17/07/2018:ABorsani:aggiunta per gestione QDR CRM-1111 Definizione Prezzi QDR
    public id selFornGrpId;

    public static Map<Id, Account> mapAccForn{

    	get{
    		if(mapAccForn==null)
    			mapAccForn = new Map<Id, Account>([select id, Name, Z_CostoManodoperaQdr__c, Z_ScontoQDR__c
				    							 from Account
				    							 where Z_DestinazioniQDR__c>0
				    							 order by name]);

    		return mapAccForn;
    	}

    	set;
    }

    static List<SelectOption> listaFornitori {

    	get{
    		if(listaFornitori==null){

    			listaFornitori = new List<SelectOption>();

    			for(Account acc: mapAccForn.values())
    				listaFornitori.add(new SelectOption(''+acc.Id, acc.Name));
    		}

    		return listaFornitori;
    	}

    	set;
    }

    public void runChange(){
		/*
		CustGrpOff foundGrp;

		selFornGrpId = ApexPages.currentPage().getParameters().get('fornGrpId');

		system.debug('$$$ selFornGrpId '+selFornGrpId);

		for(CustGrpOff cgo: gruppi)
			if(cgo.grpOff.Id==selFornGrpId){

				foundGrp = cgo;
				//cgo.textField = 'test';
				break;
			}

		selFornGrpId = null;

		system.debug('$$$ (foundGrp!=null) '+(foundGrp!=null));

		if(foundGrp!=null){

			//Estrazione dati specifici del fornitore
			if(foundGrp.selFornId!=null)
				for(Account acc: [select id, Z_CostoManodoperaQdr__c, Z_ScontoQdr__c
									from Account
									where id= :foundGrp.selFornId]){

					//Valorizzazione dati provenienti dal fornitore
					foundGrp.accForn 								= acc;
					//foundGrp.grpOff.Z_RicaricaQDR__c 				= acc.Z_ScontoQdr__c;
					foundGrp.fakeObjCostoManQMC.Z_Num14Int4Dec__c 	= acc.Z_CostoManodoperaQdr__c;

				}
			else{

				foundGrp.accForn 								= null;
				//foundGrp.grpOff.Z_RicaricaQDR__c 				= null;
				foundGrp.fakeObjCostoManQMC.Z_Num14Int4Dec__c 	= null;
			}
		}*/

	}

	public static String titleImg(Account acc){

		return Account.Z_CostoManodoperaQdr__c.getDescribe().getLabel()+': '+
				acc.Z_CostoManodoperaQdr__c+'\r\n'+
				Account.Z_ScontoQDR__c.getDescribe().getLabel()+': '+
				acc.Z_ScontoQDR__c;
	}

    @RemoteAction
    public static ResultForn retrieveInfoForn(ResultForn rf){

        system.debug('$$$ fr '+rf);

        ResultForn retRF = new ResultForn();

        if(String.isNotBlank(rf.idFornSel)){

        	if(mapAccForn.containsKey(rf.idFornSel)){

        		Account acc 		= mapAccForn.get(rf.idFornSel);

        		retRF.msgInfo 		= titleImg(acc);
        		retRF.idFornSel 	= rf.idFornSel;
        	}
        }

        if(String.isNotBlank(rf.htmlIdSelOpt)){

        	integer pos = rf.htmlIdSelOpt.lastIndexOf(':');
        	if(pos>-1){

        		retRF.htmlIdSelOpt 	= rf.htmlIdSelOpt.substring(0, pos);

        		String tmpHtmlId = retRF.htmlIdSelOpt;
        		for(integer i=0;i<2;i++){

        			pos = tmpHtmlId.lastIndexOf(':');

		        	if(pos>-1)
		        		tmpHtmlId	= tmpHtmlId.substring(0, pos);
		        }

		        retRF.htmlIdRow = tmpHtmlId;
        	}

        }

        return retRF;
    }

    public class ResultForn{

    	public String idFornSel;
    	public String htmlIdSelOpt;
    	public String htmlIdRow;

    	public String msgInfo;
    }
    //

    Integer tmpCurrPageIndex = 1;
    public Integer getTotalPages() {

        decimal retVal = 1;

        if (groupListSSC != null) {

            //Il numeratore deve essere di tipo decimal, affinché il risultato della divisione NON sia intero,
            // anche se la devisione NON restituisce un risultato intero
            decimal totalSize = groupListSSC.getResultSize();

            retVal = totalSize / groupListSSC.getPageSize();

            //system.debug('$$$ totalSize '+totalSize+' - groupListSSC.getPageSize() '+groupListSSC.getPageSize()+' - '+retVal);

            if (retVal.scale() > 0)
                retVal = retVal.setScale(0, RoundingMode.UP);

            //system.debug('$$$ TotalPages '+retVal+ '- integer.valueOf(retVal) '+integer.valueOf(retVal));
        }

        return integer.valueOf(retVal);
    }

    //***** NAVIGATION METHODS *********

    public void Previous() {

        if (groupListSSC != null) {
            groupListSSC.previous();
            getCurrPageIndex();
            reloadFieldSet();
            loadPage();
        }

    }

    public void Next() {

        if (groupListSSC != null) {
            groupListSSC.next();
            getCurrPageIndex();
            reloadFieldSet();
            loadPage();
        }
    }

    public void First() {

        if (groupListSSC != null) {
            groupListSSC.first();
            getCurrPageIndex();
            reloadFieldSet();
            loadPage();
        }
    }

    public void Last() {

        if (groupListSSC != null) {
            groupListSSC.last();
            getCurrPageIndex();
            reloadFieldSet();
            loadPage();
        }
    }

    /*public boolean gethasPrevious() {

        boolean retVal = false;

        if (groupListSSC != null)
            retVal = groupListSSC.getHasPrevious();

        return retVal;
    }

    public boolean gethasNext() {

        boolean retVal = false;

        if (groupListSSC != null)
            retVal = groupListSSC.getHasNext();

        return retVal;
    }*/

    public Integer getCurrPageIndex() {

        integer retVal = 1;
        if (groupListSSC != null)
            retVal = groupListSSC.getPageNumber();

        tmpCurrPageIndex    = retVal;
        tmpPageIndex        = String.valueOf(retVal);

        return retVal;
    }

    public String tmpPageIndex  {get; set;}



    /**
     * Method to check status of Z_Offerta__c
     * @author Andrea Borsani
     * @return [Boolean] [Status is not equals to 'In Lavorazione']
     */
    public Boolean checkStatoOfferta() {
        System.debug('Offerta_ManagePriceFast.checkStatoOfferta(): start');

        Boolean retVal = true;
        try {

            //Get Z_Offerta__c and check Status not equals to 'In Lavorazione'
            //25/01/2018:ABorsani:aggiunto campo per Z_NumeroRighe__c, Z_MassProcessing__c. Aggiunta clausola for update
            //                      CRM-940:rendere batch i processi di Definizione Prezzi e Componi per stampa preventivo
            List<Z_Offerta__c> listOffTmp = [SELECT Id, Z_Stato__c, Z_NumeroRighe__c, Z_MassProcessing__c
                                             FROM   Z_Offerta__c
                                             WHERE  Id = :idOfferta
                                             for update];

            if (!listOffTmp.isEmpty()){

                boolean isMassProcess = listOffTmp.get(0).Z_MassProcessing__c;

                String msgErr = (Cost.OFFERTA_STAGE_InLavorazione!=listOffTmp.get(0).Z_Stato__c?
                                            'E\' possibile operare quando lo stato corrisponde a [' + Cost.OFFERTA_STAGE_InLavorazione + ']. '+
                                            'Stato attuale:[' + offerta.off.Z_Stato__c + ']':
                                    isMassProcess? 'Elaborazione in corso: uscire e rientrare nella pagina': null
                                );

                if(isMassProcess){

                    //reaload offerta
                }

                if(String.isNotBlank(msgErr)){

                    isValidOff  = false;
                    retVal      = false;
                    SystemMessage.messageWarning(msgErr);
                }else
                    isValidOff = true;

            }else
                isValidOff = true;

            //25/01/2018:ABorsani:aggiunto per CRM-940:rendere batch i processi di Definizione Prezzi e Componi per stampa preventivo
            decimal minNum  = Offerta__c.getInstance().Z_MinNumRigheBatch__c;
            need2runBatch   = !listOffTmp.isEmpty() && (minNum!=null && listOffTmp[0].Z_NumeroRighe__c>=minNum);
            //

        } catch (Exception e) {

            isValidOff  = false;
            retVal      = false;
            ApexPages.addMessages(e);
        }

        System.debug('Offerta_ManagePriceFast.checkStatoOfferta(): done');

        return retVal;
    }

    /**
     * Enable column method
     */
    public void enableColumn() {
        System.debug('Offerta_ManagePriceFast.enableColumn(): start');

        isActivePrezzo  = (selectedVal == fieldPrezzo);
        isActiveSconto  = (selectedVal == fieldSconto);
        isActiveMargine = (selectedVal == fieldMargine);

        //Ricarico l'offerta
        //loadOffertaGrpRighe();

        System.debug('Offerta_ManagePriceFast.enableColumn(): done');
    }

    public void calcolaFromBlur(){
        System.debug('scatta calcolaFromBlur ' + selectedVal);
        if(selectedVal==fieldPrezzo){
            propagaValore();
        } else if (selectedVal==fieldMargine) {
            marginSetted = true;
            propagaValore();
        } else if (selectedVal==fieldSconto) {
            scontoSetted = true;
            propagaValore();
        }



    }

    //07/02/2013:ABorsani:imposta sulle righe del gruppo il valore specificato
    public void applicaManodopera() {

        try{

            if (checkStatoOfferta()) {
                    Decimal costoManodoperaSTC = fakeObjCostoManQMC.Z_Num14Int4Dec__c != null ? fakeObjCostoManQMC.Z_Num14Int4Dec__c : 0;
                for (FormuleQuadro__c fR : fakeRowsList) {
                    fR.CostoManodopera__c = costoManodoperaSTC;
                }


                //15/12/2020:fpini: Modifiche per 00042197, prevenzione errore view state
                loadListRigaOff();

                for (Z_RigaOfferta__c rigaOff : listRigaOff) {
                    if(rigaOff.Z_GruppOfferta__r.Z_QuadroMontatoCablato__c){
                        Util_OffertaManageCalcoli.calcoloManodopera(rigaOff, costoManodoperaSTC);
                    }

                    //25/01/2018:ABorsani:sostituzione per CRM-940:rendere batch i processi di Definizione Prezzi e Componi per stampa preventivo
                    //rigaOff.Z_CostoManodoperaSTC__c = costoManodoperaSTC;

                    //


                } //for(Z_RigaOfferta__c rigaOff:

                //15/12/2020:fpini: Modifiche per 00042197, prevenzione errore view state
                listRigaOff = new List<Z_RigaOfferta__c>();

                calcola('manodopera/margGG');

                /*
                //Ricavo il valore da applicare formattandolo per i valori decimali
                Decimal costoManodoperaSTC = fakeObjCostoManQMC.Z_Num14Int4Dec__c != null ? fakeObjCostoManQMC.Z_Num14Int4Dec__c : 0;

                //05/02/2018:ABorsani: aggiunto per CRM-940:rendere batch i processi di Definizione Prezzi e Componi per stampa preventivo
                if(!need2runBatch){

                    //Applico il valore sulle righe del gruppo
                    List<Z_RigaOfferta__c> listRigaOff = new List<Z_RigaOfferta__c>();

                    for (Z_RigaOfferta__c rigaOff : [select id, Z_CostoManodoperaSTC__c
                                                     from Z_RigaOfferta__c
                                                     where Z_Offerta__c = :idOfferta and Z_GruppOfferta__r.Z_QuadroMontatoCablato__c = true
                                                             for update]) {

                        //25/01/2018:ABorsani:sostituzione per CRM-940:rendere batch i processi di Definizione Prezzi e Componi per stampa preventivo
                        //rigaOff.Z_CostoManodoperaSTC__c = costoManodoperaSTC;
                        Util_OffertaManageCalcoli.calcoloManodopera(rigaOff, costoManodoperaSTC);
                        //

                        listRigaOff.add(rigaOff);
                    } //for(Z_RigaOfferta__c rigaOff:

                    update listRigaOff;

                    system.debug('$$$ listRigaOff ' + listRigaOff);
                    listRigaOff.clear();

                    //Ricarico il risultato a video
                    loadOffertaGrpRighe();
                }else{

                    //05/02/2018:ABorsani: aggiunto per CRM-940:rendere batch i processi di Definizione Prezzi e Componi per stampa preventivo
                    update new Z_Offerta__c(id=idOfferta, Z_MassProcessing__c = true);

                    //Esecuzione batch
                    Batch_DefinizionePrezzi.Param param = new Batch_DefinizionePrezzi.Param();
                    param.idOfferta         = idOfferta;
                    param.isManodopera      = true;

                    ParamValEconGruppi pveg = new ParamValEconGruppi();
                    pveg.costoManodoperaSTC     = costoManodoperaSTC;

                    param.pveg = pveg;

                    Database.executeBatch(new Batch_DefinizionePrezzi(param));

                    //Si nascondono i pulsanti per salvare
                    isValidOff = false;
                    //
                }*/

            } //if (checkStatoOfferta())

        }catch(Exception e){
            system.debug('DebugFt thisIsError 4');
            systemMessage.messageError(e);
        }
    }

    /**
     * Method to update Margine on Z_RigaOfferta__c and Z_Gruppo_Offerta__c
     * @author Andrea Borsani
     * @return [void]
     */
    public void applicaMargGG() {
        System.debug('Offerta_ManagePriceFast.applicaMargGG(): start()');

        Savepoint sp;
        try{

            //First check Z_RigaOfferta__c status
            if (checkStatoOfferta()) {

                for (FormuleQuadro__c fR : fakeRowsList) {
                    fR.MargineGG__c = fakeObjMargGG.Z_Num3Int2Dec__c != null ? fakeObjMargGG.Z_Num3Int2Dec__c : 0;
                }

                calcola('manodopera/margGG');

                Decimal margMedGG = (fakeObjMargGG.Z_Num3Int2Dec__c != null ? fakeObjMargGG.Z_Num3Int2Dec__c : 0);

                //05/02/2018:ABorsani: aggiunto per CRM-940:rendere batch i processi di Definizione Prezzi e Componi per stampa preventivo


                    //Apply value on Z_RigaOfferta__c
                    //List<Z_RigaOfferta__c> listRigaOff = new List<Z_RigaOfferta__c>();

                    //15/12/2020:fpini: Modifiche per 00042197, prevenzione errore view state
                    loadListRigaOff();

                    for (Z_RigaOfferta__c rigaOff : listRigaOff) {

                        //25/01/2018:ABorsani:sostituito per CRM-940:rendere batch i processi di Definizione Prezzi e Componi per stampa preventivo
                        Util_OffertaManageCalcoli.calcoloMarginalitaGG(rigaOff, margMedGG, isActiveMargine);
                        //



                    } //for (Z_RigaOfferta__c rigaOff

                    //15/12/2020:fpini: Modifiche per 00042197, prevenzione errore view state
                    listRigaOff = new List<Z_RigaOfferta__c>();

                /*

                    //Get Z_Gruppo_Offerta__c list and update field Z_MargineMedioGG2__c
                    List<Z_Gruppo_Offerta__c> gruppoOffertaList = [SELECT Id, Z_MargineMedioGG2__c
                                                                   FROM   Z_Gruppo_Offerta__c
                                                                   WHERE  Z_Offerta__c = :idOfferta];

                    //Iterate over Z_Gruppo_Offerta__c list
                    for (Z_Gruppo_Offerta__c grpOff : gruppoOffertaList)
                        //25/01/2018:ABorsani:sostituito per CRM-940:rendere batch i processi di Definizione Prezzi e Componi per stampa preventivo
                        //grpOff.Z_MargineMedioGG2__c = margMedGG;
                        Util_OffertaManageCalcoli.calcoloMarginalitaGruppo(grpOff, margMedGG);

                    //Update list
                    update gruppoOffertaList;
                    System.debug('Offerta_ManagePriceFast.applicaMargGG(): udpate done successfully');

                    //Reload view state
                    loadOffertaGrpRighe();
                    */


            } //if (checkStatoOfferta())

        }catch(Exception e){

            if(sp!=null)
                Database.rollback(sp);
            system.debug('DebugFt thisIsError 3');
            systemMessage.messageError(e);
        }

        System.debug('Offerta_ManagePriceFast.applicaMargGG(): done()');
    }

    /**
     * Reload Fieldset method
     */
    public void reloadFieldSet() {

        //Identifico il fieldSet sui gruppi dell'offerta in base al tipo dell'offerta
        List<Schema.FieldSet> listFsGrp = Z_Gruppo_offerta__c.sObjectType.getDescribe().FieldSets.getMap().values();
        String fieldSetName = offerta.off.Z_Tipo__c;
        for (Schema.FieldSet fs : listFsGrp)
            if (fs.getLabel() == fieldsetName) {

                fsGrp = fs;
                break;
            }

        //20/12/2017:ABorsani:aggiunta istruzione
        fsGrp = detectFieldSetQuadri(fsGrp, offerta.off);
        //
    }

    public PageReference esci() {

        return (offerta != null ? new PageReference('/' + offerta.off.Id) :
                new ApexPages.Standardcontroller(new Z_Offerta__c()).cancel());
    }



    /*
    public CustGrpOff ricalcolaSconti(CustGrpOff custGrp, String aggiorna) {
        system.debug('LaTrapDebug ricalcolaSconti before custGrp ' + custGrp + ' aggiorna ' + aggiorna);
        Offerta__c offertaCS = Offerta__c.getInstance();


        custGrp.missingCost = false;
        custGrp.grpOff     = custGrp.grpOff;

        custGrp.totVend     = custGrp.prezzoMaterialeIQUnit;

        custGrp.sconto      = custGrp.grpOff.Z_Sconto__c;
        custGrp.margine     = custGrp.grpOff.Z_Margine__c;


        //costoMontaggioQMC = grpOff.Z_CostoMontaggioQMC__c;

        /*Start montaggio campi formula
        custGrp.grpOff.Z_ValoreACQExtra__c = emptyReturnZero(custGrp.grpOff.Z_ValoreACQExtra__c);
        custGrp.grpOff.Z_CostoTrasporto__c = emptyReturnZero(custGrp.grpOff.Z_CostoTrasporto__c);
        custGrp.grpOff.Z_CostoMatConsumo__c = emptyReturnZero(custGrp.grpOff.Z_CostoMatConsumo__c);
        custGrp.grpOff.Z_MargineMedioGG2__c = emptyReturnZero(custGrp.grpOff.Z_MargineMedioGG2__c);
        custGrp.grpOff.Z_MargineTrasf__c = emptyReturnZero(custGrp.grpOff.Z_MargineTrasf__c);
        //Z_CostoMontaggioQMC__c
        //IF( Z_QuadroMontatoCablato__c, Z_MaxCostoManodoperaSTC__c * (Z_OreMDOExtra__c + Z_Tempo_Montaggio__c/60 ), 0)
        if(custGrp.grpOff.Z_QuadroMontatoCablato__c){
            custGrp.costoMontaggioQMC = emptyReturnZero(custGrp.fakeObjCostoManQMC.Z_Num14Int4Dec__c) * (emptyReturnZero(custGrp.grpOff.Z_OreMDOExtra__c) + emptyReturnZero(custGrp.grpOff.Z_Tempo_Montaggio__c)/60 );
        } else {
            custGrp.costoMontaggioQMC = 0;
        }

        //Z_CostoTrasf__c
        //IF( Z_NuovaV__c && Z_QuadroMontatoCablato__c , Z_CostoMontaggioQMC__c + Z_TotaleCostoNONBT__c + Z_ValoreACQExtra__c+ Z_CostoTrasporto__c + Z_CostoMatConsumo__c + Z_CostoRicQDR__c, 0)
        if(custGrp.grpOff.Z_QuadroMontatoCablato__c){
            custGrp.costoTrasformazioneUnit = custGrp.costoMontaggioQMC + emptyReturnZero(custGrp.grpOff.Z_TotaleCostoNONBT__c) + emptyReturnZero(custGrp.grpOff.Z_ValoreACQExtra__c)  + emptyReturnZero(custGrp.grpOff.Z_CostoTrasporto__c)  + emptyReturnZero(custGrp.grpOff.Z_CostoMatConsumo__c) + emptyReturnZero(custGrp.grpOff.Z_CostoRicQDR__c);
        } else {
            custGrp.costoTrasformazioneUnit = 0;
        }

        if(aggiorna.equals('margine')){
            System.debug('LaTrapDebug ricalcolaSconti sconto margine ' + custGrp.fakeObjMargine.Z_Perc3Int2Dec__c);



            /*sconto = 1-(AC33/((1-W33)*(1-S33))-AB33/(1-S33))/E33
            ac33 = custGrp.grpOff.Z_TotaleCostoPRI__c + costiTrasformazione;
            w33 = 1-custGrp.fakeObjMargine.Z_Perc3Int2Dec__c
            s33 = custGrp.grpOff.Z_MargineMedioGG__c
            ab33 = costiTrasformazione/offertaCS.Z_MarkupTrasf__c
            e33 = custGrp.grpOff.Z_TotaleListinoNOQMC__c

            Double margineSconto = 1-((custGrp.grpOff.Z_TotaleCostoPRI__c + custGrp.costoTrasformazioneUnit)/((1-(custGrp.fakeObjMargine.Z_Perc3Int2Dec__c/100))*(1-(custGrp.grpOff.Z_MargineMedioGG__c/100)))-(custGrp.costoTrasformazioneUnit/(offertaCS.Z_MarkupTrasf__c/100))/(1-(custGrp.grpOff.Z_MargineMedioGG__c/100)))/custGrp.grpOff.Z_TotaleListinoNOQMC__c ;

            system.debug('Debugsconto margineSconto ' + margineSconto);
            custGrp.prezzoMaterialeIQUnit = custGrp.grpOff.Z_TotaleListinoNOQMC__c * (1-(margineSconto/100));


            //Listino RR *(1-Sconto RR) Z_TotaleListinoNOQMC__c grpOff.Z_TotaleVendita__c

        } else if(aggiorna.equals('sconto')){

        } else if(aggiorna.equals('prezzo')){

        }


        //Z_TotaleCosto__c
        //IF(AND(Z_QuadroMontatoCablato__c, Z_NuovaV__c = FALSE), Z_TotaleCostoPRI__c + Z_Totale_costo_NON_BT_rivalutato__c + Z_CostoMontaggioQMC__c, Z_TotaleCostoPRI__c+ Z_CostoTrasf__c )

        custGrp.totaleCostoUnit = custGrp.grpOff.Z_TotaleCostoPRI__c + custGrp.costoTrasformazioneUnit;


        //Z_PrezzoTrasfIQ__c
        //(Z_CostoTrasf__c) / ((1 - Z_MargineMedioGG2__c ) * (1 - Z_MargineTrasf__c ))

        custGrp.grpOff.Z_MargineTrasf__c = custGrp.grpOff.Z_MargineTrasf__c>0?custGrp.grpOff.Z_MargineTrasf__c:offertaCS.Z_MarkupTrasf__c;
        custGrp.prezzoTrasformazioneIQUnit =custGrp.costoTrasformazioneUnit / ((1-(emptyReturnZero(custGrp.grpOff.Z_MargineMedioGG2__c)/100)) * (1-(emptyReturnZero(custGrp.grpOff.Z_MargineTrasf__c)/100)));

        //Z_PrezzoTrasf__c
        //Z_CostoTrasf__c /(1- Z_MargineTrasf__c )
        custGrp.prezzoTrasformazione = custGrp.costoTrasformazioneUnit/(1-((emptyReturnZero(custGrp.grpOff.Z_MargineTrasf__c)/100)));

        //Z_PrezzoNUIQ__c
        //Z_TotaleVendita__c + (Z_PrezzoTrasf__c/( 1- Z_MargineMedioGG2__c ))
        custGrp.prezzoNUIQ = emptyReturnZero(custGrp.prezzoMaterialeIQUnit) + (custGrp.prezzoTrasformazione/( 1- (emptyReturnZero(custGrp.grpOff.Z_MargineMedioGG2__c)/100)));

        //Z_TotaleGG__c
        //IF( Z_NuovaV__c = FALSE, Z_TotalePrezzoGG__c, Z_TotalePrezzoGG__c + Z_PrezzoTrasf__c )
        custGrp.prezzoTotaleGG =  emptyReturnZero(custGrp.grpOff.Z_TotalePrezzoGG__c) + custGrp.prezzoTrasformazione;


        /*End montaggio campi formula




        Decimal costoManodoperaSTC = !custGrp.grpOff.Righe_Offerta__r.isEmpty() &&
                                     custGrp.grpOff.Righe_Offerta__r[0].Z_CostoManodoperaSTC__c != null ? custGrp.grpOff.Righe_Offerta__r[0].Z_CostoManodoperaSTC__c : 0;

        custGrp.fakeObjCostoManQMC = new Z_FakeObject__c(Z_Num14Int4Dec__c = costoManodoperaSTC);

        Decimal margMeddGG = !custGrp.grpOff.Righe_Offerta__r.isEmpty() &&
                             custGrp.grpOff.Righe_Offerta__r[0].Z_MargineMedioGG__c != null ? custGrp.grpOff.Righe_Offerta__r[0].Z_MargineMedioGG__c : 0;

        custGrp.fakeObjMargGG   = new Z_FakeObject__c(Z_Perc3Int2Dec__c = margMeddGG);


        //totVendHid  = totVend;
        //scontoHid   = sconto;
        //margineHid  = margine;
        custGrp.mapHeaders  = new Map<String, String>();

        system.debug('LaTrapDebug ricalcolaSconti after custGrp ' + custGrp + ' aggiorna ' + aggiorna);

        return custGrp;
    }*/

    public PageReference calcola(String aggiorna) {

        PageReference pagina;
        Savepoint sp;

        try {
            system.debug('LaTrapDebug - calcola: checkStatoOfferta() ' + checkStatoOfferta());
            //Check Offer Status
            if (checkStatoOfferta()) {


                fakeRowsList = calcolaFakeRowsList(fakeRowsList,aggiorna);

                /*
                List<CustGrpOff> newgroupList = new List<CustGrpOff>();
                for(CustGrpOff custGrp : gruppi){
                    newgroupList.add(ricalcolaSconti(custGrp,aggiorna));
                }
                gruppi = newgroupList;
                */



            }


        } catch (Exception e) {

            if (sp != null){
                Database.rollback(sp);
            }
            system.debug('DebugFt thisIsError 1 ' + e.getStackTraceString());
            SystemMessage.messageError(e);
        }

        return null;
    }

    /**
     * Method to save RigheOfferta and Commissioning products
     * @return [description]
     */

     public void popolaGruppoOffertaList(List<FormuleQuadro__c> fakeRowsList){
         System.Debug('LaTrap START popolaGruppoOffertaList');
         List<Z_Gruppo_offerta__c> returnList = new  List<Z_Gruppo_offerta__c>();
          Decimal totVendita = 0;
          for(FormuleQuadro__c sR : fakeRowsList){
              totVendita+=sR.PrezzoNettoIQ_Input__c;
          }
         for(CustGrpOff custGrup : gruppi){
             for(FormuleQuadro__c sR : fakeRowsList){
                 //system.debug('LaTrap debug qdr ' + sR.Fornitore__c + ' ' + sR.QDR__c + ' ' + sR.PrezzoNettoIQ_Input__c );
                 //sR.recalculateFormulas();
                 if(custGrup.grpOff.Id==sR.RowId__c){
                     system.debug('Debugorder LaTrap debug OrdineStampa__c ' + sR.OrdineStampa__c );
                     custGrup.grpOff.Z_CostoMatConsumo__c = emptyReturnZero(sR.CostoMatConsumo__c);
                     custGrup.grpOff.Z_ValoreACQExtra__c = emptyReturnZero(sR.ValoreACQExtra__c);
                     custGrup.grpOff.Z_CostoTrasporto__c = emptyReturnZero(sR.CostoTrasporto__c);
                     custGrup.grpOff.Z_Fornitore__c = sR.Fornitore__c;
                     custGrup.grpOff.Z_MargineMedioGG2__c = sR.MargineGG__c;
                     custGrup.grpOff.Z_QuadroMontatoCablato__c =sR.QMC__c;
                     custGrup.grpOff.Z_Quantita__c = sR.Quantita__c;
                     custGrup.grpOff.Z_OreMDOExtra__c = sR.OreMDOExtra__c;
                     custGrup.grpOff.Z_QDR__c = sR.QDR__c;
                     custGrup.grpOff.Z_RicaricaQDR__c = sR.QDR__c ? sR.RicaricaQDR__c : null;//BICSWT-946 mricotta
                     custGrup.sconto      = sR.ScontoRR__c;
                     custGrup.margine     = sR.MargineBT__c;
                     custGrup.grpOff.OrdineStampa__c = sR.OrdineStampa__c;
                     custGrup.totVend     = totVendita;
                     custGrup.fakeObjTotVend  = new Z_FakeObject__c(Z_Num14Int4Dec__c = sR.PrezzoNettoIQ_Input__c);
                     custGrup.fakeObjTotList  = new Z_FakeObject__c(Z_Num14Int4Dec__c = sR.ListinoRR__c);
                     custGrup.fakeObjSconto   = new Z_FakeObject__c(Z_Perc3Int2Dec__c = sR.ScontoRR__c != null ? sR.ScontoRR__c  : 0);
                     custGrup.fakeObjMargine  = new Z_FakeObject__c(Z_Perc3Int2Dec__c = sR.MargineBT__c != null ? sR.MargineBT__c  : 0);
                     custGrup.selFornId =  sR.Fornitore__c;
                     Decimal costoManodoperaDefault = Z_ListinoLivelloA__c.getInstance().Z_Manodopera__c;
                     if(sR.QDR__c){//BICSWT-946 mricotta
                         custGrup.fakeObjCostoManQMC = new Z_FakeObject__c(Z_Num14Int4Dec__c = sR.CostoManodopera__c != null ? sR.CostoManodopera__c : 0);
                     }else{
                         custGrup.fakeObjCostoManQMC = new Z_FakeObject__c(Z_Num14Int4Dec__c = costoManodoperaDefault != null ? costoManodoperaDefault : 0);
                     }

                     custGrup.fakeObjMargGG   = new Z_FakeObject__c(Z_Perc3Int2Dec__c = sR.MargineGG__c != null ? sR.MargineGG__c  : 0 );

                }
             }

            }
            if(isActivePrezzo){
                isActivePrezzo = false;
                isActiveSconto = true;
            }
        }

    public Map<Id, Decimal> mapGroupMargin {public get; public set;}

    public PageReference salva() {

        if(!isApplicaValore){
            isActiveMargine = false;
            isActiveSconto = false;
            isActivePrezzo = true;
        }

        PageReference pagina;
        Savepoint sp;

        try {

            //Check Offer Status
            if (checkStatoOfferta()) {

                //Verifico se sulla riga dell'offerta è modificabile il margine GG
                //Boolean canUpdateMargMedGG = Z_RigaOfferta__c.Z_MargineMedioGG__c.getDescribe().isUpdateable();
                Boolean canUpdateMargMedGG = Util_OffertaManageCalcoli.canUpdateMargMedGG();
                Z_Offerta__c offTipo = offerta.off;

                Boolean isOffertaMargMedGG  = Util_OffertaManageCalcoli.isOffertaMargMedGG(offTipo.Z_Tipo__c);

                //Boolean isVenditaDiretta    = Util_OffertaManageCalcoli.isVendDiretta(offerta.off);   /*Dario Buitta 2023-09-08 Pulizia

                //Recupero i campi presenti nell'eventuale fieldSet per comporre la query dinamica
                String queryOff = 'SELECT Id';

                List<String> listFsmNameOff = new List<String>();

                Util_OffertaManageCalcoli.recuperaCampiOffertaDaFieldSet(offerta, listFsmNameOff);
                for(String fieldName: listFsmNameOff)
                    queryOff += ','+fieldName;

                queryOff += ' FROM Z_Offerta__c WHERE Id = :idOfferta for update';

                //Blocco l'offerta
                List<Z_Offerta__c> tmpOff = Database.query(queryOff);


                //Valorizzo i campi con i valori presenti sull'eventuale fieldSet
                Util_OffertaManageCalcoli.valorizzaCampiOffertaDaFieldSet(offerta, tmpOff, listFsmNameOff);

                List<Z_Gruppo_offerta__c> listGrp    = new List<Z_Gruppo_offerta__c>();
                List<String> listFsmNameGrp          = new List<String>();

                Decimal price,disc;
                Z_Gruppo_offerta__c tmpGrpOff, grpOff;
                SObject sObjGrp;

                Util_OffertaManageCalcoli.recuperaCampiGruppoDaFieldSet(gruppi, listFsmNameGrp);

                system.debug('margindebug salva gruppi 2 ' + gruppi);

                popolaGruppoOffertaList(fakeRowsList);

                //05/02/2018:ABorsani: aggiunto per CRM-940:rendere batch i processi di Definizione Prezzi e Componi per stampa preventivo
                if(!need2runBatch){


                    //update listGrp;

                    List<Z_RigaOfferta__c> listToUpd = new List<Z_RigaOfferta__c>();

                    Z_RigaOfferta__c tmpRigaOff;

                    Decimal costo, value, margine;
                    Map<Id, Decimal> mapGrpMarg         = new Map<Id, Decimal>();
                    Map<Id, Decimal> mapGrpSc           = new Map<Id, Decimal>();
                    Map<Id, Decimal> mapGrpPrice        = new Map<Id, Decimal>();
                    Map<Id, Decimal> mapGrpManodopera   = new Map<Id, Decimal>();
                    Map<Id, Decimal> mapGrpMargGG       = new Map<Id, Decimal>();

                    Boolean isQMC = false;

                    //29/01/2018:ABorsani:sostituita logica con metodo
                    List<Z_Gruppo_offerta__c> listGrpOff = new List<Z_Gruppo_offerta__c>();

                    Util_OffertaManageCalcoli.preparaGruppiCostoManodopera(gruppi, mapGrpManodopera, listGrpOff);
                    //

                    system.debug('margindebug salva gruppi 3 ' + gruppi);

                    if (!mapGrpManodopera.isEmpty()) {

                        //Aggiorno il costo manodopera (e il flag QMC sul gruppo) affinché il costo unitario totale sia rivalutato correttamente

                        //15/12/2020:fpini: Modifiche per 00042197, prevenzione errore view state
                        loadListRigaOff();

                        //Iterate over RigheOfferta
                        for (Z_RigaOfferta__c rigaOff : listRigaOff ){
                            //29/01/2018:ABorsani:sostituita con metodo
                            //listRigaOff.add(new Z_RigaOfferta__c(Id                      = rigaOff.id,
                            //                                     Z_CostoManodoperaSTC__c = mapGrpManodopera.get(rigaOff.Z_GruppOfferta__c)));
                            if(mapGrpManodopera.keySet().contains(rigaOff.Z_GruppOfferta__c)){
                                Util_OffertaManageCalcoli.calcoloManodopera(new Z_RigaOfferta__c(Id= rigaOff.id), mapGrpManodopera.get(rigaOff.Z_GruppOfferta__c));
                            }

                            //
                        }


                    }

                    system.debug('Debugorder LaTrap debug listRigaOff ' + listRigaOff );
                    if (!listRigaOff.isEmpty()) {
                        update listRigaOff;

                    }

                    //15/12/2020:fpini: Modifiche per 00042197, prevenzione errore view state
                    listRigaOff = new List<Z_RigaOfferta__c>();

                    system.debug('Debugorder LaTrap debug listGrpOff ' + listGrpOff );
                    update listGrpOff;




                    //Recupero il costo del gruppo da utilizzarsi per il calcolo del margine
                    Map<Id, Z_Gruppo_offerta__c> mapGrpOff = Util_OffertaManageCalcoli.getGruppiValoriEconomici(idOfferta);
                    //

                    ParamValEconGruppi pveg = new ParamValEconGruppi();
                    pveg.isActiveMargine    = isActiveMargine;
                    pveg.isActiveSconto     = isActiveSconto;
                    pveg.isActivePrezzo     = isActivePrezzo;
                    pveg.canUpdateMargMedGG = canUpdateMargMedGG;
                    pveg.isOffertaMargMedGG = isOffertaMargMedGG;
                    //pveg.isVenditaDiretta   = isVenditaDiretta;   /*Dario Buitta 2023-09-08 Pulizia
                    pveg.userPermission     = userPermission;
                    pveg.listFsmNameGrp     = listFsmNameGrp;
                    pveg.fakeObjMargine     = fakeObjMargine;
                    pveg.fakeObjSconto      = fakeObjSconto;
                    pveg.selectedPropVal    = selectedPropVal;
                    pveg.listFsmNameOff     = listFsmNameOff;
                    pveg.isApplicaValore	= isApplicaValore;

                    //09/07/2018:ABorsani: aggiunto altrimenti non viene applicata la manodopera
                    pveg.mapGrpManodopera	= mapGrpManodopera;
					//

                    Util_OffertaManageCalcoli.applicaValoriEconomiciGruppi(gruppi, mapGrpOff, pveg);

                    Set<Id> setGrpId = new Set<Id>();

                    System.debug('LaTrapDebug gruppi ' + gruppi);

                    for(CustGrpOff custGrpOff : gruppi)
                        setGrpId.add(custGrpOff.grpOff.Id);

                    system.debug('$$$ isApplicaValore '+isApplicaValore);

                    String rigaOffertaQuery = Util_OffertaManageCalcoli.getQueryValEconomRighe()+
                                              'WHERE  Z_Offerta__c = :idOfferta '+
                          (!isApplicaValore ? 'AND    Z_GruppOfferta__c in :setGrpId ' : '')+
                                              'for update';

                    //Get Z_RigaOfferta__c list by query
                    List<Z_RigaOfferta__c> rigaOffertaList = Database.query(rigaOffertaQuery);

                    Map<Id, Offerta_ManagePriceFast.CustGrpOff> mapCurrGruppi = new Map<Id, Offerta_ManagePriceFast.CustGrpOff>();

                    //Mappa gruppi pagina attuale
                    for(Offerta_ManagePriceFast.CustGrpOff custGrp: gruppi)
                        mapCurrGruppi.put(custGrp.grpOff.Id, custGrp);

                    //05/02/2018:ABorsani:aggiunto per CRM-940:rendere batch i processi di Definizione Prezzi e Componi per stampa preventivo
                    Util_OffertaManageCalcoli.applicaValoriEconomiciRighe(mapCurrGruppi, //mapOtherGruppi,
                                                                        mapGrpOff, rigaOffertaList, pveg);

                    listToUpd.addAll(pveg.listRigheToUpd);


                    /*Dario Buitta 2023-08-03 Pulizia
                    //****** Elaborazione prodotti commissioning ******

                    List<Z_ProdottoServizio__c> listProdServ = new List<Z_ProdottoServizio__c>();

                    Util_OffertaManageCalcoli.elaboraCommissioning(listProdServ, listGrpComm);*/

                    sp = Database.setSavepoint();

                    /*Dario Buitta 2023-08-03 Pulizia
                    //Aggiorno i prodotto di commissioning
                    update listProdServ;*/

                    //Aggiorno l'offerta
                    update tmpOff;

                    system.debug('Debugorder LaTrap debug listToUpd ' + listToUpd );
                    update listToUpd;
                    refreshPage = true;
                    //loadOffertaGrpRighe();
                    //loadOffertaGrpRighe();
                }else{

                    //05/02/2018:ABorsani: aggiunto per CRM-940:rendere batch i processi di Definizione Prezzi e Componi per stampa preventivo
                    update new Z_Offerta__c(id=idOfferta, Z_MassProcessing__c = true);

                    //Esecuzione batch
                    Batch_DefinizionePrezzi.Param param = new Batch_DefinizionePrezzi.Param();
                    param.idOfferta             = idOfferta;
                    param.isUpdManodoperaAndQMC = true;

                    ParamValEconGruppi pveg = new ParamValEconGruppi();
                    pveg.gruppi             = gruppi;
                    pveg.offerta            = offerta;
                    pveg.listGrpComm        = listGrpComm;
                    pveg.isActiveMargine    = isActiveMargine;
                    pveg.isActiveSconto     = isActiveSconto;
                    pveg.isActivePrezzo     = isActivePrezzo;

                    pveg.canUpdateMargMedGG = canUpdateMargMedGG;
                    pveg.isOffertaMargMedGG = isOffertaMargMedGG;

                    //pveg.isVenditaDiretta   = isVenditaDiretta;   /*Dario Buitta 2023-09-08 Pulizia
                    pveg.isApplicaValore    = isApplicaValore;

                    pveg.userPermission     = userPermission;

                    pveg.listFsmNameGrp     = listFsmNameGrp;
                    pveg.listFsmNameOff     = listFsmNameOff;

                    pveg.fakeObjMargine     = fakeObjMargine;
                    pveg.fakeObjSconto      = fakeObjSconto;

                    pveg.selectedPropVal    = selectedPropVal;

                    param.pveg = pveg;

                    Database.executeBatch(new Batch_DefinizionePrezzi(param));

                    //Si nascondono i pulsanti per salvare
                    isValidOff = false;
                    //

                } //else di if(!need2runBatch)
            }

        } catch (Exception e) {

            if (sp != null){
                Database.rollback(sp);
            }
            system.debug('DebugFt thisIsError 2 ' + e.getStackTraceString());
            SystemMessage.messageError(e);
        }

        return null;
    }

    public Decimal emptyReturnZero(Decimal value){
        return value!=null?value:0;
    }

    public class ParamValEconGruppi{

        public decimal  costoManodoperaSTC;
        public decimal  margMedGG;

        public boolean  isActiveMargine = false;
        public boolean  isActiveSconto  = false;
        public boolean  isActivePrezzo  = false;

        public boolean canUpdateMargMedGG;
        public boolean isOffertaMargMedGG;

        //public boolean isVenditaDiretta;  /*Dario Buitta 2023-09-08 Pulizia
        public Boolean isApplicaValore;

        public UserPermission__c userPermission;

        public List<String> listFsmNameGrp;
        public List<String> listFsmNameOff;

        public Map<Id, Decimal> mapGrpMarg          = new Map<Id, Decimal>();
        public Map<Id, Decimal> mapGrpSc            = new Map<Id, Decimal>();
        public Map<Id, Decimal> mapGrpPrice         = new Map<Id, Decimal>();
        public Map<Id, Decimal> mapGrpManodopera    = new Map<Id, Decimal>();
        public Map<Id, Decimal> mapGrpMargGG        = new Map<Id, Decimal>();

        public Z_FakeObject__c  fakeObjMargine;
        public Z_FakeObject__c  fakeObjSconto;

        public String selectedPropVal;

        public CustOff offerta;

        public List<CustGrpOff> gruppi;

        public List<Util_OffertaManageCalcoli.CustGrpComm>  listGrpComm;

        public List<Z_RigaOfferta__c> listRigheToUpd = new List<Z_RigaOfferta__c>();
    }

    //*************  CLASSI CUSTOM ***********************

    public class CustOff {

        public Z_Offerta__c off                         {get; set;}

        public List<Schema.FieldSetMember>  listFields  {get; set;}
        public boolean                      missingCost {get; set;}

        public CustOff(Z_Offerta__c off, Schema.FieldSet fs) {

            missingCost = false;

            this.off    = off;

            if (fs != null)
                listFields = fs.getFields();
        }
    }

    public class CustGrpOff {

		public	String				textField			{get; set;}

		//17/07/2018:ABorsani:aggiunto per QDR
		public	String				selFornId			{get; set;}
		public	List<SelectOption>	listForn			{get; set;}
		public 	Account				accForn				{get; set;}
		public	String				infoForn			{get; set;}
		//

        public Z_Gruppo_offerta__c  grpOff              {get; set;}

        public Decimal              margine             {get; set;}
        public Decimal              margineHid          {get; set;}

        public Decimal              sconto              {get; set;}
        public Decimal              scontoHid           {get; set;}

        public Z_FakeObject__c  fakeObjTotList          {get; set;}
        public Z_FakeObject__c  fakeObjTotVend          {get; set;}
        public Z_FakeObject__c  fakeObjMargine          {get; set;}
        public Z_FakeObject__c  fakeObjSconto           {get; set;}
        public Z_FakeObject__c  fakeObjCostoManQMC      {get; set;}
        public Z_FakeObject__c  fakeObjMargGG           {get; set;}

        public Decimal              totVend             {get; set;}
        public Decimal              totVendHid          {get; set;}

        public List<Schema.FieldSetMember>  fsGrpFields {get; set;}
        public Map<String, String> mapHeaders           {get; set;}

        public String selProp                           {get; set;}
        public List<SelectOption>   listProp            {get; set;}

        public boolean      missingCost                 {get; set;}



        //LaTrap nuovi campi sempre calcolati
        /*public Double costoMontaggioQMC {get; set;}
        public Double costoTrasformazioneUnit {get; set;}
        public Double totaleCostoUnit {get; set;}
        public Double prezzoTrasformazioneIQUnit {get; set;}
        public Double prezzoNUIQ {get; set;}
        public Double prezzoTrasformazione {get; set;}
        public Double prezzoTotaleGG {get; set;}
        public Double prezzoMaterialeIQUnit {get; set;}

        public Decimal emptyReturnZero(Decimal value){
            return value!=null?value:0;
        }*/

        public CustGrpOff(Z_Gruppo_offerta__c grpOff, Set<String> setProdFamiliesEditable, Schema.FieldSet fsGrp) {

            system.debug('LaTrapDebug CustGrpOff ' + grpOff + ' setProdFamiliesEditable ' + setProdFamiliesEditable + ' fsGrp ' + fsGrp);
            missingCost = false;

            this.grpOff     = grpOff;

            totVend     = grpOff.Z_TotaleVendita__c;
            sconto      = grpOff.Z_Sconto__c;
            margine     = grpOff.Z_Margine__c;

            //prezzoMaterialeIQUnit = grpOff.Z_TotaleVendita__c;

            if(fakeObjTotList==null)
                fakeObjTotList  = new Z_FakeObject__c(Z_Num14Int4Dec__c = grpOff.Z_TotaleListino__c);
            if(fakeObjTotVend==null)
                fakeObjTotVend  = new Z_FakeObject__c(Z_Num14Int4Dec__c = grpOff.Z_TotaleVendita__c);
            if(fakeObjSconto==null)
                fakeObjSconto   = new Z_FakeObject__c(Z_Perc3Int2Dec__c = grpOff.Z_Sconto__c != null ? grpOff.Z_Sconto__c  : 0);
            if(fakeObjMargine==null)
                fakeObjMargine  = new Z_FakeObject__c(Z_Perc3Int2Dec__c = grpOff.Z_Margine__c != null ? grpOff.Z_Margine__c  : 0);

            //costoMontaggioQMC = grpOff.Z_CostoMontaggioQMC__c;

            Decimal costoManodoperaSTC = !grpOff.Righe_Offerta__r.isEmpty() &&
                                         grpOff.Righe_Offerta__r[0].Z_CostoManodoperaSTC__c != null ? grpOff.Righe_Offerta__r[0].Z_CostoManodoperaSTC__c : 0;
            fakeObjCostoManQMC = new Z_FakeObject__c(Z_Num14Int4Dec__c = costoManodoperaSTC);

            Decimal margMeddGG = !grpOff.Righe_Offerta__r.isEmpty() &&
                                 grpOff.Righe_Offerta__r[0].Z_MargineMedioGG__c != null ? grpOff.Righe_Offerta__r[0].Z_MargineMedioGG__c : 0;

            if(fakeObjMargGG==null)
                fakeObjMargGG   = new Z_FakeObject__c(Z_Perc3Int2Dec__c = margMeddGG);


            //totVendHid  = totVend;
            //scontoHid   = sconto;
            //margineHid  = margine;
            mapHeaders  = new Map<String, String>();

            if (fsGrp != null) {
                fsGrpFields = fsGrp.getFields();
                for (Schema.FieldSetMember fsm : fsGrpFields)
                    mapHeaders.put(fsm.getFieldPath(), fsm.getLabel());
            }
        }
    }
    private static final Integer PAGE_SIZE = 8;
    public Integer page{get;set;}
    public Integer totalRecords{get;set;}
    public Integer totalPages{get;set;}
    public Integer startIdx{get;set;}
    public Integer endIdx{get;set;}
    //advance to next page
    public void doNext(){
        if(getHasNext()){
            this.page++;
            tmpPageIndex =''+this.page;
            getFakeRows();
        }
    }

    //advance to the previous page
    public void doPrevious(){
        if(getHasPrevious()){
            this.page--;
            tmpPageIndex =''+this.page;
            getFakeRows();
        }
    }

    public void goToPage() {

        if(Integer.valueOf(tmpPageIndex)>Integer.valueOf(totalPages)){
            tmpPageIndex = ''+totalPages;
        } else if(Integer.valueOf(tmpPageIndex)==0){
            tmpPageIndex = ''+1;
        }
        this.page = Integer.valueOf(tmpPageIndex);
        getFakeRows();

    }

    //returns whether the previous page exists
    public Boolean getHasPrevious(){
        if(this.page>1){
            return true;
        } else {
            return false;
        }
    }

    //returns whether the next page exists
    public Boolean getHasNext(){
        if(this.page<this.totalPages){
            return true;
        } else {
            return false;
        }
    }

    //return the current page of records
    public void getFakeRows(){
        //calculate the range of records for capture
        system.debug('latrap getFakeRows page ' + page + ' tmpPageIndex ' + tmpPageIndex);
        this.startIdx = (this.page-1)*PAGE_SIZE;
        this.endIdx = this.page*PAGE_SIZE;
        this.totalRecords = 0;
        //clear container for records displayed
        this.fakeRowsListPagin = new List<FormuleQuadro__c>();
        //cycle through
        for(FormuleQuadro__c formQUad : fakeRowsList){
            //capture records within the target range
            if(this.totalRecords>=this.startIdx && this.totalRecords<this.endIdx){
                this.fakeRowsListPagin.add( formQUad);
            }
            //count the total number of records
            this.totalRecords++;
        }

        //calculate total pages
        Decimal pages = Decimal.valueOf(this.totalRecords);
        System.debug('@@@pages'+ pages);
        pages = pages.divide(Decimal.valueOf(PAGE_SIZE), 2);
        System.debug('@@@pages'+ pages);
        this.totalPages = (Integer)pages.round(System.RoundingMode.CEILING);
        System.debug('@@@totalpages'+ totalPages);
        //adjust start index e.g. 1, 11, 21, 31
        this.startIdx++;
        //adjust end index
        if(this.endIdx>this.totalRecords){
            this.endIdx = this.totalRecords;
        }
        //display resource usage
        System.Debug(LoggingLevel.WARN,'@@@ LIMIT query rows: '+Limits.getQueryRows()+' / '+Limits.getLimitQueryRows());
        System.Debug(LoggingLevel.WARN,'@@@ LIMIT heap size: '+Limits.getHeapSize()+' / '+Limits.getLimitHeapSize());
        System.Debug(LoggingLevel.WARN,'@@@ LIMIT cpu time: '+Limits.getCpuTime()+' / '+Limits.getLimitCpuTime());
    }

}