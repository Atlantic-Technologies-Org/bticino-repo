/**
*	Autore:			Emanuele Martini
*	Data creazione: 21 Aprile 2009
*	Decrizione:		Classe utilizzata come wrapper per le pagine VF
*
*	Modifica:		07/07/2014:ABorsani: aggiunto calcolo del peso della singola trattativa
*					nei confronti del totale
*					09/02/2016:ABorsani: gestione calcolo importo MO erogato anche in caso di eccezione
*					Impostata versione api 35.0 da 15.0 per ottimizzare controllo sul canale
*                   01/04/2019: MRigamonti Porting Lightning/Trattativa__c
**/
public class CheckTrattativa
{
	public Trattativa__c	trat{get; set;}
	public Boolean			check{get; set;}
	public Double			moImpegnabile{get; set;}
	public decimal			peso{get; set;}
	//09/02/2016:ABorsani: aggiunto per calcolare correttamente l'importo del MO impegnato in caso di eccezione
	public Double			moImpegnato{get; set;}
	public String tipotrattativaName {get; set;}

	public CheckTrattativa(Trattativa__c trat){

		this.trat 		= trat;
		check 			= false;
		moImpegnabile 	= 0;
		moImpegnato		= 0;
		tipotrattativaName = trat.Tipo_Trattativa__c;
		//if(trat.Z_Canale__c!=null && trat.Z_Canale__c!='')
		if(String.isNotBlank(trat.Canale__c)){
			moImpegnabile	= Util_Decimal.getFieldValue(trat.Imp_MO_disp__c);
			moImpegnato		= Util_Decimal.getFieldValue(trat.Importo_MO_im__c);
		}else
			throw new MyException('Canale della trattativa non specificato. Tale valore è obbligatorio.');
			//System.assert(false,'Canale della trattativa non specificato. Tale valore è obbligatorio.');
	}
}