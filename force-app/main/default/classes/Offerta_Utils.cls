/**
*  Autore:      Andrea Borsani
*  Data creazione: 18/09/2012
*  Descrizione:  Contiene metodi di utilità generale sulle offerte
*
**/
global class Offerta_Utils {

  //10/06/2016:ABorsani:aggiunto per blocco revisione
  public static List<String> listStatusRQ = new List<String>{null,
                                Cost.OFFERTA_RICHIESTAQUADRI_DAINVIARE,
                                Cost.OFFERTA_RICHIESTAQUADRI_RIFIUTATA};

  //Contiene l'elenco delle offerte su cui l'FTC può non avere il permesso di impostare il prezzo commerciale
  public static Set<String> setOffNonValidFTC;

  static{

    setOffNonValidFTC = new Set<String>{Cost.RP_SISTEMA_CABLOFIL.toLowerCase(), Cost.RP_SISTEMA_CEB.toLowerCase(),
                      Cost.RP_SISTEMA_GAMMAP.toLowerCase(), Cost.RP_SISTEMA_BMS.toLowerCase()};
  }

  public static boolean checkNotValidOffFTC(String tipoOff){

    return tipoOff!=null? setOffNonValidFTC.contains(tipoOff.toLowerCase()) : false;
  }

  public static Z_Offerta__c recuperaOfferta(id idOff){

    String query = 'Select '+Util.createQueryWritableFields(Schema.SObjectType.Z_Offerta__c.fields.getMap())+
             ' From Z_Offerta__c '+
             ' where id=:idOff';

    return Database.query(query);

  }

  public static PageReference RecuperaGrpRigOff(Z_Offerta__c off, List<CustGrpRighe> listCustGrp,
                        List<Z_Gruppo_offerta__c> listGrpOff, Map<Id,Product2> mapProd,
                        Id estListId, Map<Id,Id> mapEstListPb){

    Offerta_Utils.CustGrpRighe tmpCustGrpRiga;

    Set<Id> setIdProd = new Set<Id>();
    List<Z_RigaOfferta__c> tmpListRigaOff;

    //Recupero i gruppi e le righe del'offerta
    String offId = off.Id;
    system.debug('$$$ offId '+off.Id);
    String query = 'Select '+Util.createQueryWritableFields(Schema.SObjectType.Z_Gruppo_offerta__c.fields.getMap());
    query    += ',   (Select '+ Util.createQueryWritableFields(Schema.SObjectType.Z_RigaOfferta__c.fields.getMap())+
               ' From Righe_offerta__r '  +
               ' order by Z_posizione__c'  +
                 ' )'              +
                ' From Z_Gruppo_offerta__c '    +
                ' where Z_Offerta__c=:offId';

    for(Z_Gruppo_offerta__c grp: Database.query(query)){

      tmpCustGrpRiga = new CustGrpRighe(grp);
      listCustGrp.add(tmpCustGrpRiga);

      //Ricavo i prodotti che compongono l'offerta per determinare prezzi e costi
      tmpListRigaOff = grp.Righe_offerta__r;
      for(Z_RigaOfferta__c rigaOff: tmpListRigaOff)
        if(!setIdProd.contains(rigaOff.Z_Prodotto__c))
           setIdProd.add(rigaOff.Z_Prodotto__c);

       //Inserisco il nuovo gruppo all'interno della lista
       listGrpOff.add(tmpCustGrpRiga.grpNew);

    } //for(Z_Gruppo_offerta__c grp

    //Esiste almeno un prodotto da copiare?
    if(!setIdProd.isEmpty()){

      Id pbeId = mapEstListPb.get(estListId);
      //system.debug('$$ pbeId '+pbeId);

      if(pbeId==null)
        return SystemMessage.messageError('Listino selezionato NON valido');

      //I prezzi dei prodotti "standard" sono da ricercare all'interno del listino selezionato
        for(Product2 prod: [Select id,ProductCode, Z_Squadra__c, Z_Squadra__r.Name,
                       Z_Squadra__r.ProductCode, Z_Costo_produzione__c, Z_CostoUnitario__c,
                    (Select Id, UnitPrice,Pricebook2Id
                     From PricebookEntries
                     where Pricebook2Id = :pbeId),
                          (Select Z_PrezzoVariabile__c
                           From Estensioni_prezzi_prodotti__r
                           where Z_Listino__c = :estListId)
                  From Product2
                  Where id in :setIdProd])
          mapProd.put(prod.Id,prod);

    } //if(!setIdProd.isEmpty())

    return null;
  }

  //MRigamonti 16/05/2019 scorporata la logica da Batch_ClonaOfferta
  // C.D.A.P.D.M.
    public static Database.QueryLocator retrieveGruppiOfferta(Set<Id> setOffOrig) {
        if(!setOffOrig.isEmpty()) {
            //Definisco la query per estrarre i gruppi dall'offerta originale
            String query = 'SELECT '+Util.createQueryWritableFields(Schema.SObjectType.Z_Gruppo_offerta__c.fields.getMap());
            query +=',Z_Offerta__r.Z_Tipo__c FROM Z_Gruppo_offerta__c '+
                    'WHERE Z_Offerta__c in :setOffOrig'+(Test.isRunningTest()?' LIMIT 1':'');

            return Database.getQueryLocator(query);
        }
        else {
            return Database.getQueryLocator([SELECT id FROM Z_Gruppo_Offerta__c WHERE id='000000000000000']);
        }
    }

  public static errorWrap clonaGruppiRigheOfferta(Z_Offerta__c OffClone, Z_Gruppo_Offerta__c grpOrig, String selRevType, Map<Id,Set<Id>> mapOffInvalidProductId, Map<Id, String> mapIdOffRes) {

        //Z_Gruppo_Offerta__c grpOrig = listGrp;
        //Id tmpGrpId = listGrp.id;
    Id tmpGrpId = grpOrig.id;

        Set<Id> setRecalcPrezziBatch = new Set<Id>();
        Map<Id, List<Z_Gruppo_offerta__c>> mapGrpOrig_GrpClone = new Map<Id, List<Z_Gruppo_offerta__c>>();

        List<Z_Gruppo_offerta__c> listGrpOff = new List<Z_Gruppo_offerta__c>();
        //Generazione lista offerte
        List<Id> listOffId = new List<Id>{};

        //Generazione gruppo clonato
        Z_Gruppo_offerta__c grpOffNew;
        //for(Id offIdNew: OffClone) {

            //Clono un gruppo alla volta in quanto non si conosce, in generale, il numero di righe presente sul gruppo
            grpOffNew = grpOrig.clone(false,false);

            //31/03/2014:ABorsani: aggiunta istruzione per pulizia campi
            Offerta_Utils.clearFieldsGrpOffertaAfterClone(grpOffNew);

            grpOffNew.Z_Offerta__c = OffClone.Id;//offIdNew;
            listOffId.add(OffClone.Id/* offIdNew */);

            if(!mapGrpOrig_GrpClone.containsKey(tmpGrpId))
                mapGrpOrig_GrpClone.put(tmpGrpId,new List<Z_Gruppo_offerta__c>{grpOffNew});
            else
                mapGrpOrig_GrpClone.get(tmpGrpId).add(grpOffNew);

            listGrpOff.add(grpOffNew);
        //}

        insert listGrpOff;

        Set<Id> setIdProd = new Set<Id>();

        //Estrazione famiglie dei prodotti speciali
        UserPermission__c userPermission    = UserPermission__c.getInstance(Userinfo.getOrganizationId());
        Set<String> setProdFamiliesEditable = new Set<String>();
        if(userPermission.ProductFamiliesEditable__c!=null)
            for(String family: userPermission.ProductFamiliesEditable__c.split(','))
                setProdFamiliesEditable.add(family.trim().toLowerCase());


        //Estrazione righe offerta per il gruppo
        String query = 'Select '+Util.createQueryWritableFields(Schema.SObjectType.Z_RigaOfferta__c.fields.getMap());
        query += //',Z_Offerta__r.Opportunity__r.Vendita_Diretta__c '+//',Z_Offerta__r.Z_Tipo__c,  '+
           ' From Z_RigaOfferta__c '+
           'where Z_Gruppofferta__c=:tmpGrpId '+
           'order by Z_posizione__c';

        List<Z_RigaOfferta__c> listRigaOffOrig = Database.query(query);

        List<Z_RigaOfferta__c> listRigaOffNew = new List<Z_RigaOfferta__c>();
        List<Z_RigaOfferta__c> tmplistRigaOff;

        //Generazione righe clonate
        for(Z_Gruppo_offerta__c grpOff: listGrpOff){

            tmplistRigaOff = listRigaOffOrig.deepClone(false, false);
            for(Z_RigaOfferta__c rigaOff: tmplistRigaOff){

                //31/03/2014:ABorsani: aggiunta istruzione per pulizia campi
                Offerta_Utils.clearFieldsRigaOffertaAfterClone(rigaOff);

                //rigaOff.Z_Offerta__c = mapOffNew.get(rigaOff.Z_Offerta__r.Z_Tipo__c).Id;
                rigaOff.Z_GruppOfferta__c   = grpOffNew.Id;
                rigaOff.Z_Offerta__c        = grpOffNew.Z_Offerta__c;

                if(!setIdProd.contains(rigaOff.Z_Prodotto__c))
                    setIdProd.add(rigaOff.Z_Prodotto__c);
            }

            listRigaOffNew.addAll(tmplistRigaOff);
        }

        //Verifico che esista almeno una riga da copiare
        if(!setIdProd.isEmpty()){

            //Estrazione listini ed estensioni listino per le offerte
            List<Id> listIdPBStd    = new List<Id>();
            List<Id> listIdEstList  = new List<Id>();

            Z_Offerta__c offNew;
            for(Id idOffNew: listOffId){

                offNew = OffClone;//mapOffClone.get(idOffNew);

                if(offNew.Z_Listino__c!=null)
                    listIdEstList.add(offNew.Z_Listino__c);

                if(offNew.Z_ListinoGG__c!=null)
                    listIdEstList.add(offNew.Z_ListinoGG__c);

                if(offNew.Z_Listino__r.Z_Listino__c!=null)
                    listIdPBStd.add(offNew.Z_Listino__r.Z_Listino__c);

                if(offNew.Z_ListinoGG__r.Z_Listino__c!=null)
                    listIdPBStd.add(offNew.Z_ListinoGG__r.Z_Listino__c);
            }

            //Recupero il listino fornitori specificato nel custom setting
            Prodotto__c prodCs = Prodotto__c.getInstance();
            List<sObject> listsObjs = new List<sObject>();
            Offerta_Utils.RecuperaListinoFornitori(prodCS.Z_ListFornitori__c, listSObjs);

            Pricebook2 pbFornit;
            Z_Listino__c estListinoFornit;

            for(sObject sObj: listsObjs)
                if(sObj instanceOf Pricebook2){     //Listino standard fornitori
                    pbFornit = (Pricebook2)sObj;
                    listIdPBStd.add(pbFornit.Id);
                }else
                    if(sObj instanceOf Z_Listino__c){   //Estensione listino standard fornitori
                        estListinoFornit = (Z_Listino__c) sObj;
                        listIdEstList.add(estListinoFornit.Id);
                    }

            //Estrazione prodotti e prezzi
            Map<Id,Product2> mapProd = new Map<Id,Product2>(
                              [Select id,ProductCode, Z_Squadra__c, Z_Squadra__r.Name, Z_NON_BT_LG__c, Family,
                                       Z_Squadra__r.ProductCode, Z_Costo_produzione__c, Z_CostoUnitario__c,
                                       // 16/11/2015 -RB: Aggiunti campi Costo PDB e Costo PDB Group
                                        Z_CostoPDB__c, Z_Costo_PDB_Group__c,
                                        // - end
                                  (Select Id, UnitPrice,Pricebook2Id
                                   From PricebookEntries
                                   where Pricebook2Id in :listIdPBStd and isActive=true),
                                  (Select Z_PrezzoVariabile__c
                                   From Estensioni_prezzi_prodotti__r
                                   where Z_Listino__c in :listIdEstList)
                                From Product2
                                Where id in :setIdProd and
                                        RecordTypeId= :Cost.RECORD_TYPE_ARTICOLO and IsActive=true]);

            //Scorrimento righe per valorizzazione prezzi
            Product2 prd;
            Map<Id,PricebookEntry> mapPBE;
            Map<Id,Z_PricebookEntry__c> mapEstPBE;
            String fam;

            Z_PricebookEntry__c estListPbe;
            PricebookEntry pbe;

            List<integer> listPosProdInvalid = new List<integer>();
            integer i=0;
            decimal price, disc, priceList;
            String res;

            for(Z_RigaOfferta__c rigaOff: listRigaOffNew){

                if(mapProd.containsKey(rigaOff.Z_Prodotto__c)){

                    prd = mapProd.get(rigaOff.Z_Prodotto__c);
                    fam = String.isNotBlank(prd.Family)? prd.Family.toLowerCase():'';

                    if(!setRecalcPrezziBatch.contains(rigaOff.Z_Offerta__c))
                        setRecalcPrezziBatch.add(rigaOff.Z_Offerta__c);
                    //24/01/2017:ABorsani:commentata logica precedente sui prodotti speciali
                    ////Se il prodotto è speciale la copia è integrale, per cui non viene apportata alcuna modifica sulle righe
                    if(!setProdFamiliesEditable.contains(fam) || offNew.Z_Tipo__c==Cost.RP_SISTEMA_CATALOGO_ESTERO){

                        //String selRevType = mapIdOffOrig.get(rigaOff.Z_Offerta__c);

                        if(selRevType == Offerta_Clona.RevType.UPD_PRICE.Name()){

                            offNew      = OffClone;//mapOffClone.get(rigaOff.Z_Offerta__c);
                            mapPBE      = new Map<Id,PricebookEntry>();
                            for(PricebookEntry currPbe: prd.PricebookEntries)
                                mapPBE.put(currPbe.Pricebook2Id, currPbe);

                            mapEstPBE   = new Map<Id,Z_PricebookEntry__c>(prd.Estensioni_prezzi_prodotti__r);

                            res = Offerta_Utils.applicaPrezziListinoBatch(prd, rigaOff, offNew, //Listino Fornitori
                                                                    (pbFornit!=null?pbFornit.Id:null),
                                                                    //Estensione lisitino Fornitori
                                                                    (estListinoFornit!=null? estListinoFornit.Id: null), mapPBE, mapEstPBE);

                            //Seganalazione errore di prodotto non valido
                            if(res!=null)
                                handleError(offNew, res, prd, listPosProdInvalid, i, mapOffInvalidProductId, mapIdOffRes);

                            rigaOff.Z_Costo__c              = (prd.Z_Costo_produzione__c!=null? prd.Z_Costo_produzione__c: 0);
                            rigaOff.Z_CostoUdM__c           = (prd.Z_CostoUnitario__c!=null?    prd.Z_CostoUnitario__c  : 0);

                            // 16/10/2015 -RB: Valorizzazione Costo PDB e Costo PDB Group
                            rigaOff.Z_Costo_PDB__c          = prd.Z_CostoPDB__c;
                            rigaOff.Z_Costo_PDB_Group__c    = prd.Z_Costo_PDB_Group__c;
                            // end

                        } //if(selRevType == Offerta_Clona.RevType.UPD_PRICE.Name())

                    //24/01/2017:ABorsani:commentata logica precedente
                    } //if(!setProdFamiliesEditable.contains(fam))

                }else{

                    //Prodotto non più attivo
                    res = '['+prd.productCode+'] non disponibile';
                    handleError(offNew, res, prd, listPosProdInvalid, i, mapOffInvalidProductId, mapIdOffRes);
                }

                i++;
            }//for(Z_RigaOfferta__c rigaOff:

            //Rimozione della clonazione delle righe non valide
            if(!listPosProdInvalid.isEmpty()){

                integer size = listPosProdInvalid.size();
                for(integer k=0;k<size;k++)
                    listRigaOffNew.remove(listPosProdInvalid[k]);
            }

        } //if(!setIdProd.isEmpty())

        if(!listRigaOffNew.isEmpty()){
            insert listRigaOffNew;

            Map<Id,Z_RigaOfferta__c> mapRigaOffNew = new Map<Id,Z_RigaOfferta__c>(listRigaOffNew);

            //Ricalcolo prezzi per sulle offerte specifiche
            List<Z_RigaOfferta__c> listROUpd = new List<Z_RigaOfferta__c>();
            String fam;
            for(Z_RigaOfferta__c rigaOff: [select id, Z_MargineMedioGG__c, Z_PrezzoListino__c, Z_PrezzoVendita__c, Z_PrezzoCommerciale__c,
                                                    Z_Sconto__c, Z_ScontoCommerciale__c, Z_Prodotto__r.Family
                                            from Z_Rigaofferta__c
                                            where id in :listRigaOffNew and Z_offerta__c in :setRecalcPrezziBatch]){

                fam = String.isNotBlank(rigaOff.Z_Prodotto__r.Family)? rigaOff.Z_Prodotto__r.Family.toLowerCase():'';

                //24/01/2017:ABorsani:commentata logica precedente sui prodotti speciali
                //if(!setProdFamiliesEditable.contains(fam))
                //  rigaOff.Z_PrezzoVendita__c  = rigaOff.Z_PrezzoListino__c * (1-(Util_decimal.getFieldValue(rigaOff.Z_Sconto__c)/100));
                //else
                //  if(rigaOff.Z_PrezzoListino__c==0)
                //      rigaOff.Z_Sconto__c = 0;

                //24/01/2017:ABorsani: nuova logica
                //05/09/2017:ABorsani: spostata in apposito metodo per CRM-793: Configurazione Import nuovo file da tipre con campi per nuovo pricing
                calcolaPrezzoVendita(rigaOff, rigaOff.Z_Sconto__c);
                //
                System.debug('LATRAP2 override qui');
                rigaOff.Z_PrezzoCommerciale__c  = Util_decimal.getFieldValue(rigaOff.Z_PrezzoVendita__c) * (1-(Util_decimal.getFieldValue(rigaOff.Z_ScontoCommerciale__c)/100));
                rigaOff.Z_MargineMedioGG__c     = mapRigaOffNew.get(rigaOff.Id).Z_MargineMedioGG__c;

                listROUpd.add(rigaOff);
                System.debug('LATRAP2 override qui 2 ' + rigaOff.Z_PrezzoCommerciale__c);
            }

            if(!listROUpd.isEmpty())
                update listROUpd;

            //Aggiorno ulteriormente affinchè le regole di flusso NON intervengano
            //update listRigaOffNew;
        }

    return new errorWrap(mapOffInvalidProductId, mapIdOffRes);
  }

    private static void handleError(Z_Offerta__c offNew, String res, Product2 prd, List<Integer> listPosProdInvalid, integer i, Map<Id,Set<Id>> mapOffInvalidProductId, Map<Id, String> mapIdOffRes){

        Set<Id> setInvalProdId;

        if(!mapOffInvalidProductId.containsKey(offNew.Id)) {
            addError(offNew, res, mapIdOffRes);

            mapOffInvalidProductId.put(offNew.Id, new Set<Id>{prd.Id});
        }
    else {
            setInvalProdId = mapOffInvalidProductId.get(offNew.Id);

            if(!setInvalProdId.contains(prd.Id)){
                setInvalProdId.add(prd.Id);
                addError(offNew, res, mapIdOffRes);
            }
        }

        //Rilevamento righe da rimuovere
        if(!listPosProdInvalid.isEmpty())
            listPosProdInvalid.add(0,i);
        else
            listPosProdInvalid.add(i);
    }

    private static void addError(Z_Offerta__c offNew, String res, Map<Id, String> mapIdOffRes){

        if(!mapIdOffRes.containsKey(offNew.Id))
            mapIdOffRes.put(offNew.Id, res);
        else{
            res = mapIdOffRes.get(offNew.Id) +';'+res;
            mapIdOffRes.put(offNew.Id, res);
        }
    }

  //MRigamonti wrapper class to maintain the reference -_-
  public class errorWrap {
    public Map<Id,Set<Id>> mapOffInvalidProductId;
    public Map<Id, String> mapIdOffRes;

    public errorWrap(){
      mapOffInvalidProductId = new Map<Id,Set<Id>>();
      mapIdOffRes = new Map<Id, String>();
    }

    public errorWrap(Map<Id,Set<Id>> invProd, Map<Id, String> offRes){
      mapOffInvalidProductId = invProd;
      mapIdOffRes = offRes;
    }
  }

    //05/09/2017:ABorsani:creato metodo per CRM-793: Configurazione Import nuovo file da tipre con campi per nuovo pricing
    public static void calcolaPrezzoVendita(Z_RigaOfferta__c rigaOff, decimal sconto){

        if(rigaOff.Z_PrezzoListino__c==0)
            rigaOff.Z_Sconto__c = 0;

        if(rigaOff.Z_PrezzoListino__c!=null)
            rigaOff.Z_PrezzoVendita__c  = rigaOff.Z_PrezzoListino__c * (1-(Util_decimal.getFieldValue(sconto)/100));
    }

  public static void InserisciGruppiRigheOfferta(Z_Offerta__c off, List<CustGrpRighe> listCustGrp,
                      List<Z_Gruppo_offerta__c> listGrpOff, Map<Id,Product2> mapProd){

    //Inserisco i gruppi
    if(!listGrpOff.isEmpty()){

      //Imposto sul gruppo l'id dell'offerta
      for(Z_Gruppo_offerta__c grpOff:listGrpOff)
        grpOff.Z_Offerta__c = off.Id;

      insert listGrpOff;

      List<Z_RigaOfferta__c> listRigaOff = new List<Z_RigaOfferta__c>();

      Product2 prd;
      //Scorro le righe per impostare id offerta/gruppo, prezzi e costi
      for(CustGrpRighe currGrpRiga:listCustGrp)
        for(Z_RigaOfferta__c rigaoff: currGrpRiga.listRigheOff){

          rigaOff.Z_Offerta__c     = off.Id;
          rigaOff.Z_GruppOfferta__c   = currGrpRiga.grpNew.Id;

          /* ABorsani: commentato perché la copia è integrale
          if(mapProd.containsKey(rigaOff.Z_Prodotto__c)){

            prd = mapProd.get(rigaOff.Z_Prodotto__c);

            rigaOff.Z_Costo__c             = (prd.Z_Costo_produzione__c!=null? prd.Z_Costo_produzione__c      : 0);
            rigaOff.Z_CostoUdM__c          = (prd.Z_CostoUnitario__c!=null?   prd.Z_CostoUnitario__c        : 0);
            rigaOff.Z_PrezzoListinoFisso__c      = (!prd.PricebookEntries.isEmpty()? prd.PricebookEntries[0].UnitPrice   : 0);
            rigaOff.Z_PrezzoUnitarioVariabile__c   = (!prd.Estensioni_prezzi_prodotti__r.isEmpty()? prd.Estensioni_prezzi_prodotti__r[0].Z_PrezzoVariabile__c : 0);

          }else{
            //Prodotto non trovato: imposto tutti i valori a 0

            rigaOff.Z_Costo__c             = 0;
            rigaOff.Z_CostoUdM__c          = 0;
            rigaOff.Z_PrezzoListinoFisso__c      = 0;
            rigaOff.Z_PrezzoUnitarioVariabile__c   = 0;
          }
          */

          listRigaOff.add(rigaOff);

        } //for(Z_RigaOfferta__c rigaoff: currGrpRiga.listRigheOff)

      if(!listRigaOff.isEmpty()){
        insert listRigaOff;
        //Aggiorno ulteriormente affinchè le regole di flusso NON intervengano
        update listRigaOff;
      }

    } //if(!listGrpOff.isEmpty())

  }

  //31/03/2014:ABorsani: creato per rimuovere i valori da alcuni campi dopo la clonazione
  public static void clearFieldsOffertaAfterClone(Z_Offerta__c off){

    off.Z_NomeUnivoco__c         = null;
    off.Z_DataApprRichiestaQuadri__c   = null; //Campo Richiesta Quadri
    off.Z_FlagRichiestaQuadri__c     = false; //Campo Richiesta Quadri
    off.Z_RevisioneComm__c            = false;
        off.Z_RevisioneTecnica__c         = false;
        off.Z_Motivo__c            = null;
        off.Z_NumCommessa__c        = null;
        off.Z_CodiceCertificato__c      = null;

  }

  //31/03/2014:ABorsani: rimuovere i valori da alcuni campi a seguito della clonazione
  public static void clearFieldsGrpOffertaAfterClone(Z_Gruppo_offerta__c grpOff){

    grpOff.Z_DaInviare__c    = false;//Campo Richiesta Quadri
     grpOff.Z_Inviato__c      = false;//Campo Richiesta Quadri
     grpOff.Z_DataInvio__c    = null; //Campo Richiesta Quadri
     grpOff.Z_TotaleGGFinale__c   = null; //Campo Richiesta Quadri

    grpOff.Z_AccessoPost__c    = null; //Campo Richiesta Quadri
    grpOff.Z_ArrivoCavi__c    = null; //Campo Richiesta Quadri
    grpOff.Z_FormaSegreg__c    = null; //Campo Richiesta Quadri
    grpOff.Z_GradoProtezioneIP__c = null; //Campo Richiesta Quadri
    grpOff.Z_NumPosizione__c  = null; //Campo Richiesta Quadri
    grpOff.Z_PosizMorset__c    = null; //Campo Richiesta Quadri
  }

  //31/03/2014:ABorsani: rimuove i valori da alcuni campi a seguito della clonazione
  public static void clearFieldsRigaOffertaAfterClone(Z_RigaOfferta__c rigaOff){

     rigaOff.Z_GruppOfferta__c     = null;
     rigaOff.Z_Offerta__c        = null;
     rigaOff.Z_PrezzoCommerciale__c   = null;
     rigaOff.Z_ScontoCommerciale__c   = null;

     //02/03/2015:ABorsani: rimossi dalla clonazione i campi per il risolutore
     rigaOff.Z_Datarisolutore__c    = null;
     rigaOff.Z_elaborazioneRisolutore__c = false;
     rigaOff.Z_ErroreRisolutore__c  = null;

  }

  //09/01/2013:ABorsani: restituisce l'id della squadra QMC
  public static Product2 getSquadraQMC(){

    //Recupero la squadra QMC da custom setting
       Prodotto__c prodCS = Prodotto__c.getInstance();
       if(prodCS.Z_ProductCodeSquadraQMC__c==null)
         throw new MyException('Non e\' stata configurata la squadra QMC: contattare l\'amministratore di sistema');

       List<Product2> listSquadraQMC =[select id, Name
                       from Product2
                       where productCode= :prodCS.Z_ProductCodeSquadraQMC__c and Z_QMC__c=true
                           and Z_Squadra__c=null and Z_Macrofamiglia__c!=null and isActive=true];

       if(listSquadraQMC.isEmpty() || listSquadraQMC.size()>1)
         throw new MyException('Squadra QMC non valida: contattare l\'amministratore di sistema');

    return listSquadraQMC[0];
  }

  //24/01/2013:ABorsani: restituisce il listino GG e la sua estensione
  public static boolean RecuperaListinoGG(List<sObject> listSObjs){

    boolean retVal = true;

        List<Pricebook2> listGG = [select id
                       from Pricebook2
                       where name like :(Cost.Listino_GG+'%') and isActive=true];

      if(!listGG.isEmpty()){

        listSObjs.add(listGG[0]);

            for(Z_Listino__c listino: [select Id, Name, Z_Listino__c
                                       from Z_Listino__c
                                       where Z_Listino__c=:listGG[0].Id])

              listSObjs.add(listino);

      }else{

        SystemMessage.messageError('Non e\' attivo o non esiste il listino GG. Contattare l\'amministratore di sistema.');
         retVal = false;
      } //else di if(!listGG.isEmpty())

    return retVal;
  }

  //24/01/2013:ABorsani: restituisce il listino fornitori e la sua estensione
  public static void RecuperaListinoFornitori(String nomeListFornitori, List<sObject> listSObjs){


    //I prodotti con un certo prefisso devono essere ricercati in un listino ad hoc
      List<Pricebook2> listPbFornitori = [select id,name,isActive
                        from Pricebook2
                        where name like :nomeListFornitori];//prodCS.Z_ListFornitori__c];


        if(!listPbFornitori.isEmpty()){

        listSObjs.add(listPbFornitori[0]);

        //L'estensione del listino fornitori sarà utilizzato per recuperare il prezzo variabile
        List<Z_Listino__c> listEstListFornit = [select id
                          from Z_Listino__c
                          where Z_Listino__c=:listPbFornitori[0].Id];

        if(!listEstListFornit.isEmpty())
          listSObjs.add(listEstListFornit[0]);

      } //if(!listPbFornitori.isEmpty())

  }

  //28/01/2013:ABorsani: verifica se il listino GG sia attivo
  public static boolean checkListinoGGAttivo(){

    List<Pricebook2> listGG = [select id
                       from Pricebook2
                       where name like :(Cost.Listino_GG+'%') and isActive=true];

        return !listGG.isEmpty();

  }

  public static boolean checkOffertaNonValidFTC(){

    return false;
  }



  public class CustGrpRighe{

    public Z_Gruppo_offerta__c     grpOrig     {get; set;}
    public Z_Gruppo_offerta__c     grpNew      {get; set;}
    public List<Z_RigaOfferta__c>  listRigheOff  {get; set;}

    public CustGrpRighe(Z_Gruppo_offerta__c grpOrig){

      listRigheOff = new List<Z_RigaOfferta__c>();
      //grpNew = new Z_Gruppo_offerta__c(Name = grpOrig.Name, Z_Descrizione__c = grpOrig.Z_Descrizione__c, Z_QuadroMontatoCablato__c = grpOrig.Z_QuadroMontatoCablato__c);

      grpNew = grpOrig.clone();

      //31/03/2014:ABorsani: aggiunta istruzione per pulizia campi
      clearFieldsGrpOffertaAfterClone(grpNew);

      Z_RigaOfferta__c tmpRiga;
      for(Z_RigaOfferta__c rigaOff: grpOrig.Righe_offerta__r){

        tmpRiga = rigaOff.clone(false);

        //31/03/2014:ABorsani:sostituita con metodo
        ////10/01/2014:ABorsani:svuotamento campi
         //tmpRiga.Z_GruppOfferta__c     = null;
         //tmpRiga.Z_Offerta__c          = null;
         //tmpRiga.Z_PrezzoCommerciale__c   = null;
         //tmpRiga.Z_ScontoCommerciale__c   = null;
         //
         clearFieldsRigaOffertaAfterClone(tmpRiga);

        listRigheOff.add(tmpRiga);
      }
    }

  }

  //12/11/2013:ABorsani: poiché lo sconto deriva da un calcolo, per gestire la precisione, devo
  // 1) prima moltiplicare il numero per 100
  // 2) effettuare lo scale
  // 3) dividere il numero per 100
  // ad es. se disc = 0,488290 --> allora l'arrontondamento deve avvenire sul valore 48,8290 anziché 0,488290
  // affinché disc diventi 48,83 , ovvero 0,4883 , anziché 0,49 come nel secondo caso
  public static decimal arrotondaSconto(decimal disc, integer scaleSconto){

    disc *= 100;

        if(disc.scale()>scaleSconto)
            disc = disc.setScale(scaleSconto,RoundingMode.HALF_UP);

        disc /=100;

    return disc;
  }

  public static Id getCodaRichiedenteId(String nome){

    system.debug('mydeb gcri nome ' + nome);
    Id retVal;

    for(Z_Preventivista__c coda : [ select id,Name from Z_Preventivista__c where Name= :nome]){
      system.debug('mydeb gcri coda.Name ' + coda.Name+'- Id ' + coda.Id);
      if(coda.Name==nome){
        retVal = coda.Id;
        break;
      }
    }


    return retVal;
  }

  //25/02/2014:ABorsani: creato metodo per rimuovere i valori ND
  //        dai campi indirizzo presi da quelli del cantiere
  public static void RichQuadri_IndTrasporto(Z_Offerta__c off){

    RichPrevCost__c rpCS = RichPrevCost__c.getInstance();
    off.Z_TrasportoCap__c     = (off.Z_TrasportoCap__c==rpCS.Z_NotDefined__c? '': off.Z_TrasportoCap__c);
    off.Z_TrasportoCitta__c   = (off.Z_TrasportoCitta__c==rpCS.Z_NotDefined__c? '': off.Z_TrasportoCitta__c);
    off.Z_TrasportoProvincia__c = (off.Z_TrasportoProvincia__c==rpCS.Z_NotDefined__c? '': off.Z_TrasportoProvincia__c);

  }

  //18/03/2014:ABorsani: creato metodo per generazione nome offerta
  public static String generaNomeOfferta(String nomePrev, String tipoOff){
    return nomePrev+'-'+tipoOff+'-001';
  }

  //18/03/2014:ABorsani: valorizza il richiedente sul campo "In Carico" sull'offerta generata
  public static void impostaInCaricoRichiedente(Z_Offerta__c off, Offerta__c offCS){

    Id codaRichedId = Offerta_Utils.getCodaRichiedenteId(offCS.Z_CodaRichiedente__c);
    if(codaRichedId==null)
      throw new MyException('Non esistono la coda del Richiedente/Preventivista: contattare l\'amministratore del sistema');

    //03/02/2014:ABorsani: aggiunta istruzione per code workflow
    off.Z_Code_Preventivazione__c = codaRichedId;
  }

  //24/03/2014:ABorsani: creato metodo che restituisce
  public static List<Z_Offerta__c> getOffertaQuadri(Id rpId, boolean isForUpdate, boolean checkStatoRichQuadri){

    //21/05/2015:SAnastasi:gestione feedback:modificata condizione
    /*
    List<String> listStatusRP = new List<String>{Cost.RP_STAGE_ACCETTATA_TRATT,
                          Cost.RP_STAGE_ACCETTATA_NOTRATT,
                          Cost.RP_STAGE_ACCETTATA,
                          Cost.RP_STAGE_APPROVATA,
                          Cost.RP_STAGE_ORDACQ,
                          Cost.RP_STAGE_PERSA};
    */
    List<String> listStatusRP = new List<String>{Cost.RP_STAGE_ORDACQ,
                          Cost.RP_STAGE_ACCETTATA_NOTRATT,
                          Cost.RP_STAGE_APPROVATA,
                          Cost.RP_STAGE_PERSA};
    //

    //20/12/2016:ABorsani: aggiunte anche offerte varianti
    List<String> statusOff = new List<String>{ Cost.OFFERTA_STAGE_InOfferta,
                          Cost.OFFERTA_STAGE_ORDACQ,
                          Cost.OFFERTA_STAGE_ACCRICHVAR };

    Set<String> tipoOff = new Set<String>{
      Cost.RP_SISTEMA_QUADRI
    };

    return Database.query(
          'select id,Name, Z_Preventivista__c, Z_TrasportoCAP__c,Z_TrasportoCitta__c,Z_Codice__c, Z_Esecutore__c,Z_NomeUnivoco__c,Z_Progettista__c, Z_Prezzo_Minimo__c,'+
            //Recupero lo stato della richiesta quadri solo se necessario, per evitare che l'oggetto utilizzato
            //per DML generi anomalie di processo
              (checkStatoRichQuadri? 'Z_StatoRichiestaQuadri__c,': '')+
           '  Z_DataOrdine__c, Z_DataConsegna__c, Z_DescrLavoro__c, Z_Email_GGVD__c, Z_EmailCertSchemi__c,Z_Fax_GGVD__c,Z_FTCQuadri__c,'+
           '  Z_TrasportoIndirizzo__c, Z_NumOrdine_GGVD__c, Z_NoteFTC__c, Z_PersonaContatto__c,Z_TrasportoProvincia__c, Z_RiferimentoTecnico__c,'+
           '  Z_TelefonoRifTec__c, Z_TrasportoTelefono__c, Z_TrasportoTipo__c, Z_TrasportoDa__c, Z_NumCommessa__c,Z_ConsegnaPresso__c,'+

           '  Z_IntestDichConf__c, Z_NomeIntest__c, Z_IndirizzoIntest__c ,Z_CAPIntest__c, Z_CittaIntest__c, Z_ProvIntest__c,'+
           //'  Z_IntestDichConf__c,Z_IntestDichConf__r.Name, Z_IntestDichConf__r.Z_Posta_Elettronica__c, Z_IntestDichConf__r.BillingStreet,'+
          //'  Z_IntestDichConf__r.BillingPostalCode, Z_IntestDichConf__r.BillingCity, Z_IntestDichConf__r.BillingState,'+

          '  Z_IntestCliente__c,Z_IntestCliente__r.Name, Z_IntestCliente__r.Z_Posta_Elettronica__c, Z_IntestCliente__r.BillingStreet,'+
          '  Z_IntestCliente__r.BillingPostalCode, Z_IntestCliente__r.BillingCity, Z_IntestCliente__r.BillingState,'+

          '  Opportunity__c, Opportunity__r.OwnerId, Opportunity__r.Description, '+/* // BICSWITCHON aggiungere HW Opportunity__r.Vendita_Diretta__c,*/
          '  Opportunity__r.Cantiere_via__c, Opportunity__r.Cantiere_CAP__c, Opportunity__r.Cantiere_citta__c,'+
          '  Opportunity__r.Cantiere_provincia__c, Opportunity__r.Name,'+

          '  Opportunity__r.AccountId, Opportunity__r.Account.Z_Posta_Elettronica__c,'+
          '  Opportunity__r.Account.Fax, Opportunity__r.Account.Phone, Opportunity__r.Account.BillingStreet,'+
          '  Opportunity__r.Account.Z_IdCliente__c, Opportunity__r.Account.BillingCity,'+
          '  Opportunity__r.Account.BillingPostalCode, Opportunity__r.Account.BillingState,'+

            //
            //Opportunity__r.Z_Installatore__c, Opportunity__r.Z_Installatore__r.Name,
            //Opportunity__r.Z_Installatore__r.Z_Posta_Elettronica__c, Opportunity__r.Z_Installatore__r.BillingStreet,
            //Opportunity__r.Z_Installatore__r.BillingPostalCode, Opportunity__r.Z_Installatore__r.BillingCity,
            //Opportunity__r.Z_Installatore__r.BillingState,
            //

          '  Opportunity__r.Account__c, Opportunity__r.Account__r.Name,'+
          '  Opportunity__r.Account__r.Z_Posta_Elettronica__c,Opportunity__r.Account__r.Fax,'+
          '  Opportunity__r.Account__r.Z_IDCliente__c, Opportunity__r.Account__r.BillingCity,'+

          '  Z_Cliente_GGVD__c, Z_Cliente_GGVD__r.Name, Z_Cliente_GGVD__r.Z_Posta_Elettronica__c, Z_Cliente_GGVD__r.Fax,'+
          '  Z_Cliente_GGVD__r.Z_IDCliente__c, Z_Cliente_GGVD__r.BillingCity  '+
              ' from Z_Offerta__c'+
            ' where Opportunity__c=:rpId'+
             '   and Z_Stato__c in :statusOff'+
             '   and Z_Tipo__c IN :tipoOff'+
           //  '   and Opportunity__r.Fase__c in :listStatusRP '+
             (isForUpdate?'for update':'')
         );
  }

  //27/03/2014:ABorsani: valorizza l'ente preventivatore nel campo "In carico" sull'offerta generata
  public static void impostaInCaricoPreventivista(Z_Offerta__c off, Offerta__c offCS, List<String> sistemi, String region){

    Id codaPrevId = Offerta_Utils.getCodaPrevId(offCS.Z_CodaPreventivista__c, sistemi, region);
    if(codaPrevId==null)
      throw new MyException('Non esistela coda del Preventivista: contattare l\'amministratore del sistema');

    off.Z_Code_Preventivazione__c = codaPrevId;
  }

  //Recupera la coda del preventivista per lo specifico sistema
  public static Id getCodaPrevId(String nomePrev, List<String> sistemi, String region){

    Id retVal;

    //Recuperi i preventivatori abilitati per il sistema e la region del preventivo
    for(Z_Preventivista__c p: getPreventivatori(sistemi, region))
      if(p.Z_Funzione__c==nomePrev){

        retVal = p.Id;
        break;
      }

    return retVal;
  }

  //27/03/2014:ABorsani: restituisce l'elenco dei preventivatori
  public static List<Z_Preventivista__c> getPreventivatori(List<String> sistemi, String region){

    //25/06/2018:ABorsani: sostituzione campo Z_Region__c con Z_Area__c CRM-1073: nuova org vendita
    //EScudo, da ricommentare dopo rilascio
    return [Select Z_Area__c, Z_Region__c,
            Z_Preventivista__c, Z_Funzione__c, Z_Ente__c,
            OwnerId, Name, Id
         From   Z_Preventivista__c
         where  Z_Preventivista__c = true and
             (Z_Ente__c IN :sistemi or Z_ente__c =null) and
             //(Z_Region__c = :region or Z_Region__c=null)
             (Z_Area__c = :region or Z_Area__c=null)
         ];

  }

  //01/09/2015:ABorsani: restituisce l'elenco dei preventivatori per più region
  public static List<Z_Preventivista__c> getPreventivatori(List<String> sistemi, List<String> region){

    //25/06/2018:ABorsani: sostituzione campo Z_Region__c con Z_Area__c CRM-1073: nuova org vendita
    //EScudo, da ricommentare dopo rilascio
    return [Select Z_Area__c,Z_Region__c,
            Z_Preventivista__c, Z_Funzione__c, Z_Ente__c,
            OwnerId, Name, Id
         From   Z_Preventivista__c
         where  Z_Preventivista__c = true and
             (Z_Ente__c IN :sistemi or Z_ente__c =null) and
             //(Z_Region__c IN :region or Z_Region__c=null)
             (Z_Area__c IN :region or Z_Area__c = null)
         ];

  }

  //01/09/2015:ABorsani: creato metodo per generazione varianti
  public static Map<Id,Z_Offerta__c> recuperaOfferte(Set<id> listIdOff){

    String query = 'Select '+Util.createQueryWritableFields(Schema.SObjectType.Z_Offerta__c.fields.getMap())+
             ' From Z_Offerta__c '+
             ' where id in :listIdOff';

    return new Map<Id,Z_Offerta__c>((List<Z_Offerta__c>)Database.query(query));
  }

  //07/09/2015:ABorsani:creato metodo per recuperare prezzo listino
  public static void applicaPrezziListino(Product2 prod, Z_RigaOfferta__c ro, Z_Offerta__c off, Id pbFornitId, Id estFornId){
    system.debug('applicaPrezziListino prod.PriceBookEntries ' + prod.PriceBookEntries);
    if(!prod.PriceBookEntries.isEmpty()){
      system.debug('applicaPrezziListino prod.Z_NON_BT_LG__c ' + prod.Z_NON_BT_LG__c);
          if(!prod.Z_NON_BT_LG__c){  //Prodotto NON associato al listino fornitori
        system.debug('applicaPrezziListino prod.Z_NON_BT_LG__c ' + prod.Z_NON_BT_LG__c);
            for(PriceBookEntry pbe:prod.PriceBookEntries){
          system.debug('applicaPrezziListino pbe.Pricebook2Id ' + pbe.Pricebook2Id + ' off.Z_Listino_ID__c ' + off.Z_Listino_ID__c + ' off.Z_ListinoGG_ID__c ' + off.Z_ListinoGG_ID__c);

              if(pbe.Pricebook2Id==off.Z_Listino_ID__c)
                ro.Z_PrezzoListinoFisso__c = pbe.UnitPrice;      //Prezzo del listino di riferimento
              else
                if(pbe.Pricebook2Id==off.Z_ListinoGG_ID__c)
                  ro.Z_ListinoGG_Fisso__c = pbe.UnitPrice;    //Prezzo del listino GG
        }

          }else{  //Prodotto associato al listino fornitori

            for(PriceBookEntry pbe:prod.PriceBookEntries){
          system.debug('applicaPrezziListino pbe.Pricebook2Id ' + pbe.Pricebook2Id + ' pbFornitId ' + pbFornitId + ' off.Z_ListinoGG_ID__c ' + off.Z_ListinoGG_ID__c);

                if(pbe.Pricebook2Id==pbFornitId)
                  ro.Z_PrezzoListinoFisso__c = pbe.UnitPrice;      //Prezzo del listino fornitori
                else
                  if(pbe.Pricebook2Id==off.Z_ListinoGG_ID__c)
                    ro.Z_ListinoGG_Fisso__c = pbe.UnitPrice;    //Prezzo del listino GG
        }
          }

      } //if(!prod.PriceBookEntries.isEmpty())

      //20/11/2012:ABorsani: controllo esistenza prezzo listino
    if(ro.Z_PrezzoListinoFisso__c==null)
      ro.Z_NoPrezzoListino__c = true;

    //12/02/2013:ABorsani: controllo esistenza prezzo listino GG
    if(ro.Z_ListinoGG_Fisso__c==null)
      ro.Z_NoPrezzoListinoGG__c = true;

    system.debug('applicaPrezziListino prod.Estensioni_prezzi_prodotti__r ' + prod.Estensioni_prezzi_prodotti__r);
    if(!prod.Estensioni_prezzi_prodotti__r.isEmpty()){  //Gestione prezzi variabili
      system.debug('applicaPrezziListino prod.Z_NON_BT_LG__c ' + prod.Z_NON_BT_LG__c);
            if(!prod.Z_NON_BT_LG__c){  //Prodotto NON associato al listino fornitori

              for(Z_PriceBookEntry__c pbeEx:prod.Estensioni_prezzi_prodotti__r){
          system.debug('applicaPrezziListino pbeEx.Z_Listino__c ' + pbeEx.Z_Listino__c + ' off.Z_Listino__c ' + off.Z_Listino__c + ' off.Z_ListinoGG__c ' + off.Z_ListinoGG__c );
          if(pbeEx.Z_Listino__c==off.Z_Listino__c)
                    ro.Z_PrezzoUnitarioVariabile__c = pbeEx.Z_PrezzoVariabile__c;  //Prezzo del listino di riferimento
                  else
                    if(pbeEx.Z_Listino__c==off.Z_ListinoGG__c)
                      ro.Z_ListinoGG_Var__c = pbeEx.Z_PrezzoVariabile__c;      //Prezzo del listino GG

        }

            }else{  //Prodotto associato al listino fornitori

              for(Z_PriceBookEntry__c pbeEx:prod.Estensioni_prezzi_prodotti__r){
          system.debug('applicaPrezziListino pbeEx.Z_Listino__c ' + pbeEx.Z_Listino__c + ' estFornId ' + estFornId  + ' off.Z_ListinoGG__c ' + off.Z_ListinoGG__c );
          if(pbeEx.Z_Listino__c==estFornId)
                  ro.Z_PrezzoUnitarioVariabile__c = pbeEx.Z_PrezzoVariabile__c;  //Prezzo del listino fornitori
                else
                    if(pbeEx.Z_Listino__c==off.Z_ListinoGG__c)
                      ro.Z_ListinoGG_Var__c = pbeEx.Z_PrezzoVariabile__c;      //Prezzo del listino GG
        }

            }

        } //if(!prod.Estensioni_prezzi_prodotti__r.isEmpty())

  }

  //Calcola il prezzo di vendita e commerciale sulle varianti con gli sconti provenienti dal preventivo originale
  public static void calcolaPrezziVariante(Z_RigaOfferta__c rigaOff){
     // System.debug('LATRAP3 override qui  '  );
    rigaOff.Z_PrezzoVendita__c     = rigaOff.Z_PrezzoListino__c * (1-(Util_decimal.getFieldValue(rigaOff.Z_Sconto__c)/100));
    rigaOff.Z_PrezzoCommerciale__c   = rigaOff.Z_PrezzoListino__c * (1-(Util_decimal.getFieldValue(rigaOff.Z_ScontoCommerciale__c)/100));
    //  System.debug('LATRAP3 override qui 2 ' + rigaOff.Z_PrezzoCommerciale__c);
    system.debug('$$$ rigaOff.Z_PrezzoListino__c '+rigaOff.Z_PrezzoListino__c+' - Z_Sconto__c '+rigaOff.Z_Sconto__c+' - rigaOff.Z_PrezzoVendita__c '+rigaOff.Z_PrezzoVendita__c+
          ' - rigaOff.Z_ScontoCommerciale__c '+rigaOff.Z_ScontoCommerciale__c +' - rigaOff.Z_PrezzoCommerciale__c '+rigaOff.Z_PrezzoCommerciale__c);
  }

  //07/09/2015:ABorsani:creato metodo per recuperare prezzo listino
  public static String applicaPrezziListinoBatch(Product2 prod, Z_RigaOfferta__c ro, Z_Offerta__c off, Id pbFornitId, Id estFornId,
                          Map<Id,PricebookEntry> mapPBE ,  Map<Id,Z_PricebookEntry__c> mapEstPBE){

    String retVal;
        if(!prod.Z_NON_BT_LG__c){  //Prodotto NON associato al listino fornitori

          system.debug('$$$ mapPBE.get(off.Z_Listino_ID__c) '+mapPBE.get(off.Z_Listino_ID__c)+' - off.Z_Listino_ID__c '+off.Z_Listino_ID__c);
          if(mapPBE.containsKey(off.Z_Listino_ID__c)){

            ro.Z_PrezzoListinoFisso__c = mapPBE.get(off.Z_Listino_ID__c).UnitPrice;      //Prezzo del listino di riferimento

            system.debug('$$$ mapPBE.get(off.Z_ListinoGG_ID__c) '+mapPBE.get(off.Z_ListinoGG_ID__c)+' - off.Z_ListinoGG_ID__c '+off.Z_ListinoGG_ID__c);
        ro.Z_ListinoGG_Fisso__c = (mapPBE.containsKey(off.Z_ListinoGG_ID__c)? mapPBE.get(off.Z_ListinoGG_ID__c).UnitPrice :0);    //Prezzo del listino GG
          }else
            retVal = '['+prod.productCode+'] non presente a listino';

        }else{  //Prodotto associato al listino fornitori

          if(mapPBE.containsKey(pbFornitId)){

            system.debug('$$$ mapPBE.get(pbFornitId) '+mapPBE.get(pbFornitId));
            ro.Z_PrezzoListinoFisso__c = mapPBE.get(pbFornitId).UnitPrice;          //Prezzo del listino fornitori
        ro.Z_ListinoGG_Fisso__c = (mapPBE.containsKey(off.Z_ListinoGG_ID__c)?mapPBE.get(off.Z_ListinoGG_ID__c).UnitPrice:0);    //Prezzo del listino GG

          }else
            retVal = '['+prod.productCode+'] non presente a listino';
        }

      //20/11/2012:ABorsani: controllo esistenza prezzo listino
    if(ro.Z_PrezzoListinoFisso__c==null)
      ro.Z_NoPrezzoListino__c = true;

    //12/02/2013:ABorsani: controllo esistenza prezzo listino GG
    if(/* // BICSWITCHON !off.Opportunity__r.Vendita_Diretta__c &&*/ ro.Z_ListinoGG_Fisso__c==null)
      ro.Z_NoPrezzoListinoGG__c = true;

    //*** Gestione prezzi variabili ***
        if(!prod.Z_NON_BT_LG__c){  //Prodotto NON associato al listino fornitori

      ro.Z_PrezzoUnitarioVariabile__c = mapEstPBE.containsKey(off.Z_Listino__c)? mapEstPBE.get(off.Z_Listino__c).Z_PrezzoVariabile__c:0;  //Prezzo del listino di riferimento
      ro.Z_ListinoGG_Var__c = mapEstPBE.containsKey(off.Z_ListinoGG__c)? mapEstPBE.get(off.Z_ListinoGG__c).Z_PrezzoVariabile__c:0;  //Prezzo del listino GG

        }else{  //Prodotto associato al listino fornitori

          ro.Z_PrezzoUnitarioVariabile__c = mapEstPBE.containsKey(estFornId)? mapEstPBE.get(estFornId).Z_PrezzoVariabile__c: 0;      //Prezzo del listino fornitori
      ro.Z_ListinoGG_Var__c = mapEstPBE.containsKey(off.Z_ListinoGG__c)? mapEstPBE.get(off.Z_ListinoGG__c).Z_PrezzoVariabile__c: 0;  //Prezzo del listino GG
        }

    return retVal;
  }

  //16/11/2015:ABorsani:aggiunto metodo
  public static Map<Id, Z_Listino__c> RecuperaEstListino(Set<String> setEstList){

    return new Map<Id, Z_Listino__c>([select id,Name,Z_Listino__c, Z_Listino_GG_Correlato__c
                                        from Z_Listino__c
                                        where id in :setEstList]);

  }

  //14/03/2017:ABorsani:aggiunta estrazione etichette da elenco di selezione tipo offerta
  //      CRM-681:Cambiare BMS in SUPPORTO PROGETTI
  public static Map<String, Schema.PickListEntry> describeTipoOff(){

    Map<String, Schema.PickListEntry> mapPE = new Map<String, Schema.PickListEntry>();
    for(Schema.PickListEntry pe: Z_Offerta__c.Z_Tipo__c.getDescribe().getPickListValues())
      mapPE.put(pe.getValue().toLowerCase(), pe);

    return mapPE;
  }

        //MRicotta Segnalazione clonazione O-2020-061324-Quadri-006
        public static errorWrap clonaGruppiRigheOfferta(Z_Offerta__c OffClone, Map<Id,Z_Gruppo_Offerta__c> mapGrpOrig, String selRevType, Map<Id, Set<Id>> mapOffInvalidProductId, Map<Id, String> mapIdOffRes) {

        //Z_Gruppo_Offerta__c grpOrig = listGrp;
        //Id tmpGrpId = listGrp.id;


        Set<Id> setRecalcPrezziBatch = new Set<Id>();
        Map<Id, Id> mapGrpClone_GrpOrig = new Map<Id, Id>();

        List<Z_Gruppo_offerta__c> listGrpOff = new List<Z_Gruppo_offerta__c>();
        //Generazione lista offerte
        List<Id> listOffId = new List<Id>{};
        listOffId.add(OffClone.Id/* offIdNew */);

        List<Id> listGrpOrigId = new List<Id>();

        for(Z_Gruppo_Offerta__c grpOrig : mapGrpOrig.values()){

            Id tmpGrpId = grpOrig.id;
            //Generazione gruppo clonato
            Z_Gruppo_offerta__c grpOffNew;
            //for(Id offIdNew: OffClone) {

            //Clono un gruppo alla volta in quanto non si conosce, in generale, il numero di righe presente sul gruppo
            grpOffNew = grpOrig.clone(false, false);

            //31/03/2014:ABorsani: aggiunta istruzione per pulizia campi
            Offerta_Utils.clearFieldsGrpOffertaAfterClone(grpOffNew);

            grpOffNew.Z_Offerta__c = OffClone.Id;//offIdNew;
            grpOffNew.GruppoOffertaOriginale__c = tmpGrpId;


            mapGrpClone_GrpOrig.put(grpOffNew.Id, tmpGrpId);

            listGrpOff.add(grpOffNew);
            listGrpOrigId.add(tmpGrpId);
            //}
        }
        insert listGrpOff;

        Set<Id> setIdProd = new Set<Id>();

        //Estrazione famiglie dei prodotti speciali
        UserPermission__c userPermission = UserPermission__c.getInstance(Userinfo.getOrganizationId());
        Set<String> setProdFamiliesEditable = new Set<String>();
        if (userPermission.ProductFamiliesEditable__c != null)
            for (String family : userPermission.ProductFamiliesEditable__c.split(','))
                setProdFamiliesEditable.add(family.trim().toLowerCase());


        //Estrazione righe offerta per il gruppo
        String query = 'Select ' + Util.createQueryWritableFields(Schema.SObjectType.Z_RigaOfferta__c.fields.getMap());
        query += //',Z_Offerta__r.Opportunity__r.Vendita_Diretta__c '+//',Z_Offerta__r.Z_Tipo__c,  '+
                ' From Z_RigaOfferta__c ' +
                        'where Z_Gruppofferta__c IN :listGrpOrigId ' +
                        'order by Z_posizione__c';

        List<Z_RigaOfferta__c> listRigaOffOrig = Database.query(query);


        Map<Id, List<Z_RigaOfferta__c>> mapRigaOffOrig = new Map<Id, List<Z_RigaOfferta__c>>();
        for(Z_RigaOfferta__c rigOff : listRigaOffOrig){
            List<Z_RigaOfferta__c> listRighe = mapRigaOffOrig.get(rigOff.Z_Gruppofferta__c) != null ? mapRigaOffOrig.get(rigOff.Z_Gruppofferta__c) : new List<Z_RigaOfferta__c>();
            listRighe.add(rigOff);
            mapRigaOffOrig.put(rigOff.Z_Gruppofferta__c,listRighe);
        }
        List<Z_RigaOfferta__c> listRigaOffNew = new List<Z_RigaOfferta__c>();
        List<Z_RigaOfferta__c> tmplistRigaOff;

        //Generazione righe clonate
        for (Z_Gruppo_offerta__c grpOff : listGrpOff) {
            String idGrpOffOrig = grpOff.GruppoOffertaOriginale__c;

            List<Z_RigaOfferta__c> listRigaOff =  mapRigaOffOrig.get(idGrpOffOrig);
            if(listRigaOff!=null){

                tmplistRigaOff = listRigaOff.deepClone(false, false);
                for (Z_RigaOfferta__c rigaOff : tmplistRigaOff) {

                    //31/03/2014:ABorsani: aggiunta istruzione per pulizia campi
                    Offerta_Utils.clearFieldsRigaOffertaAfterClone(rigaOff);

                    //rigaOff.Z_Offerta__c = mapOffNew.get(rigaOff.Z_Offerta__r.Z_Tipo__c).Id;
                    rigaOff.Z_GruppOfferta__c = grpOff.Id;
                    rigaOff.Z_Offerta__c = grpOff.Z_Offerta__c;

                    if (!setIdProd.contains(rigaOff.Z_Prodotto__c))
                        setIdProd.add(rigaOff.Z_Prodotto__c);
                }

                listRigaOffNew.addAll(tmplistRigaOff);
            }
        }

        //Verifico che esista almeno una riga da copiare
        if (!setIdProd.isEmpty()) {

            //Estrazione listini ed estensioni listino per le offerte
            List<Id> listIdPBStd = new List<Id>();
            List<Id> listIdEstList = new List<Id>();

            Z_Offerta__c offNew;
            for (Id idOffNew : listOffId) {

                offNew = OffClone;//mapOffClone.get(idOffNew);

                if (offNew.Z_Listino__c != null)
                    listIdEstList.add(offNew.Z_Listino__c);

                if (offNew.Z_ListinoGG__c != null)
                    listIdEstList.add(offNew.Z_ListinoGG__c);

                if (offNew.Z_Listino__r.Z_Listino__c != null)
                    listIdPBStd.add(offNew.Z_Listino__r.Z_Listino__c);

                if (offNew.Z_ListinoGG__r.Z_Listino__c != null)
                    listIdPBStd.add(offNew.Z_ListinoGG__r.Z_Listino__c);
            }

            //Recupero il listino fornitori specificato nel custom setting
            Prodotto__c prodCs = Prodotto__c.getInstance();
            List<sObject> listsObjs = new List<sObject>();
            Offerta_Utils.RecuperaListinoFornitori(prodCS.Z_ListFornitori__c, listSObjs);

            Pricebook2 pbFornit;
            Z_Listino__c estListinoFornit;

            for (sObject sObj : listsObjs)
                if (sObj instanceOf Pricebook2) {     //Listino standard fornitori
                    pbFornit = (Pricebook2) sObj;
                    listIdPBStd.add(pbFornit.Id);
                } else
                        if (sObj instanceOf Z_Listino__c) {   //Estensione listino standard fornitori
                            estListinoFornit = (Z_Listino__c) sObj;
                            listIdEstList.add(estListinoFornit.Id);
                        }

            //Estrazione prodotti e prezzi
            Map<Id, Product2> mapProd = new Map<Id, Product2>(
            [
                    Select id,ProductCode, Z_Squadra__c, Z_Squadra__r.Name, Z_NON_BT_LG__c, Family,
                            Z_Squadra__r.ProductCode, Z_Costo_produzione__c, Z_CostoUnitario__c,
                            // 16/11/2015 -RB: Aggiunti campi Costo PDB e Costo PDB Group
                            Z_CostoPDB__c, Z_Costo_PDB_Group__c,
                            // - end
                    (
                            Select Id, UnitPrice,Pricebook2Id
                            From PricebookEntries
                            where Pricebook2Id in :listIdPBStd and isActive = true
                    ), (
                            Select Z_PrezzoVariabile__c
                            From Estensioni_prezzi_prodotti__r
                            where Z_Listino__c in :listIdEstList
                    )
                    From Product2
                    Where id in :setIdProd and
                    RecordTypeId = :Cost.RECORD_TYPE_ARTICOLO and IsActive = true
            ]);

            //Scorrimento righe per valorizzazione prezzi
            Product2 prd;
            Map<Id, PricebookEntry> mapPBE;
            Map<Id, Z_PricebookEntry__c> mapEstPBE;
            String fam;

            Z_PricebookEntry__c estListPbe;
            PricebookEntry pbe;

            List<integer> listPosProdInvalid = new List<integer>();
            integer i = 0;
            decimal price, disc, priceList;
            String res;

            for (Z_RigaOfferta__c rigaOff : listRigaOffNew) {

                if (mapProd.containsKey(rigaOff.Z_Prodotto__c)) {

                    prd = mapProd.get(rigaOff.Z_Prodotto__c);
                    fam = String.isNotBlank(prd.Family) ? prd.Family.toLowerCase() : '';

                    if (!setRecalcPrezziBatch.contains(rigaOff.Z_Offerta__c))
                        setRecalcPrezziBatch.add(rigaOff.Z_Offerta__c);
                    //24/01/2017:ABorsani:commentata logica precedente sui prodotti speciali
                    ////Se il prodotto è speciale la copia è integrale, per cui non viene apportata alcuna modifica sulle righe
                    if (!setProdFamiliesEditable.contains(fam) || offNew.Z_Tipo__c == Cost.RP_SISTEMA_CATALOGO_ESTERO) {

                        //String selRevType = mapIdOffOrig.get(rigaOff.Z_Offerta__c);

                        if (selRevType == Offerta_Clona.RevType.UPD_PRICE.Name()) {

                            offNew = OffClone;//mapOffClone.get(rigaOff.Z_Offerta__c);
                            mapPBE = new Map<Id, PricebookEntry>();
                            for (PricebookEntry currPbe : prd.PricebookEntries)
                                mapPBE.put(currPbe.Pricebook2Id, currPbe);

                            mapEstPBE = new Map<Id, Z_PricebookEntry__c>(prd.Estensioni_prezzi_prodotti__r);

                            res = Offerta_Utils.applicaPrezziListinoBatch(prd, rigaOff, offNew, //Listino Fornitori
                                    (pbFornit != null ? pbFornit.Id : null),
                                    //Estensione lisitino Fornitori
                                    (estListinoFornit != null ? estListinoFornit.Id : null), mapPBE, mapEstPBE);

                            //Seganalazione errore di prodotto non valido
                            if (res != null)
                                handleError(offNew, res, prd, listPosProdInvalid, i, mapOffInvalidProductId, mapIdOffRes);

                            rigaOff.Z_Costo__c = (prd.Z_Costo_produzione__c != null ? prd.Z_Costo_produzione__c : 0);
                            rigaOff.Z_CostoUdM__c = (prd.Z_CostoUnitario__c != null ? prd.Z_CostoUnitario__c : 0);

                            // 16/10/2015 -RB: Valorizzazione Costo PDB e Costo PDB Group
                            rigaOff.Z_Costo_PDB__c = prd.Z_CostoPDB__c;
                            rigaOff.Z_Costo_PDB_Group__c = prd.Z_Costo_PDB_Group__c;
                            // end

                        } //if(selRevType == Offerta_Clona.RevType.UPD_PRICE.Name())

                        //24/01/2017:ABorsani:commentata logica precedente
                    } //if(!setProdFamiliesEditable.contains(fam))

                } else {

                    //Prodotto non più attivo
                    res = '[' + prd.productCode + '] non disponibile';
                    handleError(offNew, res, prd, listPosProdInvalid, i, mapOffInvalidProductId, mapIdOffRes);
                }

                i++;
            }//for(Z_RigaOfferta__c rigaOff:

            //Rimozione della clonazione delle righe non valide
            if (!listPosProdInvalid.isEmpty()) {

                integer size = listPosProdInvalid.size();
                for (integer k = 0; k < size; k++)
                    listRigaOffNew.remove(listPosProdInvalid[k]);
            }

        } //if(!setIdProd.isEmpty())

        if (!listRigaOffNew.isEmpty()) {
            insert listRigaOffNew;

            Map<Id, Z_RigaOfferta__c> mapRigaOffNew = new Map<Id, Z_RigaOfferta__c>(listRigaOffNew);

            //Ricalcolo prezzi per sulle offerte specifiche
            List<Z_RigaOfferta__c> listROUpd = new List<Z_RigaOfferta__c>();
            String fam;
            for (Z_RigaOfferta__c rigaOff : [
                    select id, Z_MargineMedioGG__c, Z_PrezzoListino__c, Z_PrezzoVendita__c, Z_PrezzoCommerciale__c,
                            Z_Sconto__c, Z_ScontoCommerciale__c, Z_Prodotto__r.Family
                    from Z_Rigaofferta__c
                    where id in :listRigaOffNew and Z_offerta__c in :setRecalcPrezziBatch
            ]) {

                fam = String.isNotBlank(rigaOff.Z_Prodotto__r.Family) ? rigaOff.Z_Prodotto__r.Family.toLowerCase() : '';

                //24/01/2017:ABorsani:commentata logica precedente sui prodotti speciali
                //if(!setProdFamiliesEditable.contains(fam))
                //  rigaOff.Z_PrezzoVendita__c  = rigaOff.Z_PrezzoListino__c * (1-(Util_decimal.getFieldValue(rigaOff.Z_Sconto__c)/100));
                //else
                //  if(rigaOff.Z_PrezzoListino__c==0)
                //      rigaOff.Z_Sconto__c = 0;

                //24/01/2017:ABorsani: nuova logica
                //05/09/2017:ABorsani: spostata in apposito metodo per CRM-793: Configurazione Import nuovo file da tipre con campi per nuovo pricing
                calcolaPrezzoVendita(rigaOff, rigaOff.Z_Sconto__c);
                //
                System.debug('LATRAP2 override qui');
                rigaOff.Z_PrezzoCommerciale__c = Util_decimal.getFieldValue(rigaOff.Z_PrezzoVendita__c) * (1 - (Util_decimal.getFieldValue(rigaOff.Z_ScontoCommerciale__c) / 100));
                rigaOff.Z_MargineMedioGG__c = mapRigaOffNew.get(rigaOff.Id).Z_MargineMedioGG__c;

                listROUpd.add(rigaOff);
                System.debug('LATRAP2 override qui 2 ' + rigaOff.Z_PrezzoCommerciale__c);
            }

            if (!listROUpd.isEmpty())
                update listROUpd;

            //Aggiorno ulteriormente affinchè le regole di flusso NON intervengano
            //update listRigaOffNew;
        }

        return new errorWrap(mapOffInvalidProductId, mapIdOffRes);
    }

}