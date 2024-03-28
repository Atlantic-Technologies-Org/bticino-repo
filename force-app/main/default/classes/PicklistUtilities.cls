/*
*	Autore: 			Andrea Borsani
*	Data creazione:		04/01/2012
*	Modifica:			-
*	Descrizione:		Contiene metodi relativi alle picklist
*
*/
global class PicklistUtilities {

	// PICKLIST SELEZIONE MESE
	public static List<SelectOption> getMonths()
	{
		List<SelectOption> options = new List<SelectOption>();
		options.add(new SelectOption('01','Gennaio'));
		options.add(new SelectOption('02','Febbraio'));
		options.add(new SelectOption('03','Marzo'));
		options.add(new SelectOption('04','Aprile'));
		options.add(new SelectOption('05','Maggio'));
		options.add(new SelectOption('06','Giugno'));
		options.add(new SelectOption('07','Luglio'));
		options.add(new SelectOption('08','Agosto'));
		options.add(new SelectOption('09','Settembre'));
		options.add(new SelectOption('10','Ottobre'));
		options.add(new SelectOption('11','Novembre'));
		options.add(new SelectOption('12','Dicembre'));
		return options;
	}
}