program Project1;

uses
  windows,
  messages,
  kol,kolgif;  //,shellapi
 type
  PQuestion=^TQuestion;
  TQuestion=record
   Name: String[255];
   ResultCount:Integer;
   ResiltText: array[0..10] of String[255];
   ResiltValue: array[0..10] of boolean;
  end;
//{$R *.res}
{$R Project1.res}
{$R pic.res}
var
ExOption:PControl;//Форма для выбора режима нумерации
GroupBox:Pcontrol;//Группировка кнопок в одну область Выбор режима
RadioDefNum: PControl; //Радиобатн для выбора режима  нумерации вопросов по умолчанию
RadioAltNum: Pcontrol; //Радиобатн для выбора альтернатиного режима нумерации вопросов
RadioNoNum:  PControl; //Радиобатн для выбора режима "Без нумерации"
RadioAsIs:  PControl;  //Радиобатн для выбора режима "Как есть просмотр сохраненной нумерации"

BooleanDefNum: Boolean; //Флаг нумерации вопросов "По умолчанию 123.."
BooleanAltNum: Boolean; //Флаг нумерации вопросов "Альтернативный режим"
BooleanNoNum:  Boolean; //Флаг без нумерации
BooleanAsIs:   Boolean; //Флаг Нумерация как есть
SLNum: PStrList; //Для альтернативной нумерации

SL: PStrList; //для добавления ссылок-картинок
{первая форма}  //About,

pb,pb1,label1,// CloseBttn,
label5, //,label4, label3

{вторая форма} NewWizard,

DaBttn,CanclBttn,
EditBox1,//ComboBox1,

{третья форма}  QRez,

Toolbar2,ResultView,QuestionTreeView,Splitter1,

{четвёртая форма} EditQst,

L1,L2,EB1,Bt1,Bt2,QuestionCheckList,B1,B2,

{пятая диалог}  InptQ,

{Главная форма}
form,Toolbar1:PControl;
ImageList3{,ImageList2}:PImageList;
Menu:pMenu;  Gif: pGif;

ProjectName:String[255];
//********************** //Главный список
QuestionList:pList;
QAddLIst:pList;
//*********************
Dialog:pOpenSaveDialog;f:file; j,ResultQ,k:integer;
index:integer;//используется для проверки на пустые поля

TV_DragItem: Integer;

IsSaved,IsSaved2:boolean;

SavedPos,SavedPos2: TRect;

//s1,s2:string;
PicStream:PStream;

HintWND,HintWND2,HintWND3: HWND;

 TI: TToolInfo;

 Tips: array[0..9] of PChar = (
   'Ввод названия теста',
   'Выбор типа теста',
   '',
   'Создать тест',
   'Закрыть окно',
   'Ввод вопроса',
   'Добавить ответ',
   'Удалить ответ',
   'Создать вопрос',
   'Создать ответ');
Puth_Text:pcontrol;

DialogWasCanceled:Boolean;
//==========================
FormGetFromTo: Pcontrol;
Panel_Include: Pcontrol;
LabelFrom: Pcontrol;
EditFrom: Pcontrol;
LabelTo: Pcontrol;
EditTo: Pcontrol;
Bt_Da:Pcontrol;
Bt_No:Pcontrol;
LabelInfo:Pcontrol;
LabelNum:Pcontrol;
LabelIz:Pcontrol;
//ChBox_Fixe_Data: PControl;// ЧекБокс для запоминания  "Текущего значения С и До"
//Label_Fixe_Data: PControl;
DataWasFixed: Boolean; (* Флаг о фиксации данных\ по умолчанию False *)
EditFromText:String;
EditToText:String;
GroupBoxGetFrom:Pcontrol;
OneTool:Pcontrol;
//-------------
CountOfFiles: Integer; //количество выбранных файлов
a: array[ 0..MAX_PATH ] of string; //260  массив для хранения спсика файлов
cur_i:Integer; //итератор для текущего файла при групповом выделении файлов
//K_before_preLoad:integer;//Значение k до загрузки в основной список!!!
//Функция
function AB00(dummy:pointer;var Msg: tagMSG;var Rslt: Integer): Boolean;
begin
      Result := False;
    if (Msg.message = WM_MOVE) or (Msg.message = WM_SIZE) then
    form.BoundsRect := Form.BoundsRect;
end;
function GetText(S1:String):String;
var r,r1 :Integer;
begin
r1:=length(s1);
r:=pos(' ',s1);
Result:=copy(s1,r,r1);
end;
//область для процедур
procedure mousemove(Dummy:pointer;Sender: PControl; var Mouse: TMouseEventData );
begin
with TI do
 begin
   cbSize:=sizeof(TI);
   uFlags:=TTF_SUBCLASS;
   hWnd:=Sender.GetWindowHandle;
   uID:=0;
   Rect.Left:=Sender.ClientRect.Left;
   Rect.Top:=Sender.ClientRect.Top;
   Rect.Right:=Sender.ClientRect.Right;
   Rect.Bottom:=Sender.ClientRect.Bottom;
   hInst:=HInstance;
   lpszText:=Tips[Sender.Tag];
   form.StatusText[0]:=Tips[Sender.Tag];
 end;
if Assigned(EditQst) then SendMessage(HintWnd3,TTM_ADDTOOL,0,DWORD(@TI)) else begin
if Assigned(NewWizard) then SendMessage(HintWnd2,TTM_ADDTOOL,0,DWORD(@TI)) else
SendMessage(HintWnd,TTM_ADDTOOL,0,DWORD(@TI));
end;
end;
procedure FormShow(DummySelf,Sender: PControl);
begin  // if QuestionList <> nil then
 QuestionList:= NewList;
 QAddList:= NewList;
 //Msgok('QuestionList.Count '+Int2str(QuestionList.Count) )
end;
procedure FormDestroy(DummySelf,Sender: PControl);
begin
 QuestionList.Free;
 QAddList.Free;
 DestroyWindow(HintWnd);
 if SLNum <> nil then SLNum.Free
end;
procedure DrawPaint( Dummy: Pointer; Sender: PControl; DC: HDC );
begin
Gif.StretchDraw(PB.Canvas.Handle,PB.Canvas.ClipRect);
end;


procedure DaClickB(Dummy:pointer;Sender:PControl; var mouse:TMouseEventData);
begin
if EditBox1.text<>'' then
      begin
      //QuestionCheckList.LVColAdd('Colum1', taLeft, (ResultView.Width - 4));
      QuestionCheckList.LVColAdd('colum1',taleft,(QuestionCheckList.Width+350));
      QuestionCheckList.LVItemAdd(EditBox1.text);
      InptQ.ModalResult := -1;
      end;
end;
procedure CloseCanclB3(Dummy:pointer;Sender:PControl; var mouse:TMouseEventData);
begin
InptQ.ModalResult := -1;
end;

procedure InptQResize(Sender: PObj);
begin
EditBox1.Width := InptQ.Width - 16;
end;
function MoveSize2(dummy:pointer;var Msg: tagMSG;var Rslt: Integer): Boolean;
begin
      Result := False;
    if (Msg.message = WM_MOVE) or (Msg.message = WM_SIZE) then begin
                               GetWindowRect(InptQ.Handle, SavedPos2);
                                                      IsSaved2 := true;
                                                             end;
end;
{'Добавить Новый ответ'}
procedure Bt2click(Dummy:pointer;Sender:PControl; var mouse:TMouseEventData);
begin
// if InputQuery('Новый ответ', 'Введите текст ответа:', Str) then
if not IsSaved2 then
InptQ:=NewForm(EditQst,'Новый ответ').SetSize( 274,128 ).CenterOnParent else
InptQ:=NewForm(EditQst,'Новый ответ').SetSize(SavedPos2.Right - SavedPos2.Left, SavedPos2.Bottom - SavedPos2.Top).SetPosition( SavedPos2.Left, SavedPos2.Top );
//.SetPosition( 367, 248 );
InptQ.Style := Form.Style and not (WS_MINIMIZEBOX or WS_MAXIMIZEBOX);//отключаем кнопку раскрыть и минимизировать
InptQ.Font.FontName := 'MS Sans Serif';
InptQ.Font.FontCharset := 0;
InptQ.Tag:=2; //HINT
InptQ.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));
InptQ.OnResize:=TonEvent(MakeMethod(nil,@InptQResize));
InptQ.OnMessage:=TOnMessage(MakeMethod(nil,@MoveSize2));

label1:= NewLabel(InptQ, 'Введите текст ответа:').SetPosition( 6, 16 ).SetSize(148, 0 );
EditBox1:= NewEditBox(InptQ, [  ] ).SetPosition( 6, 38).SetSize( 258, 0);
EditBox1.Color := clWindow;
//EditBox1.OnKeyDown:=Tonkey(MakeMethod(nil,@EditBox1Entr));

DaBttn:=NewButton( InptQ, 'Да' ).SetPosition( 46, 65 ).SetSize( 75, 25 );
DaBttn.OnClick:=TonEvent(MakeMethod(nil,@DaClickB));
DaBttn.Tag:=9; //HINT
DaBttn.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));

CanclBttn :=NewButton( InptQ, 'Отмена' ).SetPosition( 134, 65 ).SetSize( 75, 25 );
CanclBttn.OnClick:=TonEvent(MakeMethod(nil,@CloseCanclB3));
CanclBttn.Tag:=4; //HINT
CanclBttn.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));
InptQResize(sender);
InptQ.ShowModal;
InptQ.Free;
end;
{'Удалить'}
procedure Bt1click(Dummy:pointer;Sender:PControl; var mouse:TMouseEventData);
begin
 if QuestionCheckList.LVCurItem<>-1 then
  QuestionCheckList.LVDelete(QuestionCheckList.LVCurItem);
end;
{'Отмена создания вопроса'}
procedure CloseBtn(Dummy:pointer;Sender:PControl; var mouse:TMouseEventData);
begin
EditQst.ModalResult := -1;
toolbar2.TBButtonEnabled[0]:=True
end;
 {'Да Создать новый вопрос'}
procedure DaBtn(Dummy:pointer;Sender:PControl; var mouse:TMouseEventData);
var
 i:Integer;
 NewQuest:PQuestion;
begin
 NewQuest:=New(PQuestion);
 NewQuest.Name:=int2str(k)+' '+EB1.Text;  k:=k+1;
 NewQuest.ResultCount:=QuestionCheckList.LVCount;
for i:= 0 to NewQuest.ResultCount-1 do
  begin
   NewQuest.ResiltText[i]:=QuestionCheckList.LVItems[i,0];
   if QuestionCheckList.LVItemStateImgIdx[i]=2 then NewQuest.ResiltValue[i]:=true else NewQuest.ResiltValue[i]:=false;
  end;

 QuestionList.Add(NewQuest);

  //Создаю новый элемент в дереве    //tvinsert(0,0,NewQuest.name);
 with QuestionTreeView^ do begin
 j:=TVInsert( 0, 0,NewQuest.Name);
 TVItemData[j]:=NewQuest;
  Font.FontStyle:=[fsunderline];
                           end;
  EditQst.ModalResult := -1;
  toolbar2.TBButtonEnabled[0]:=True
  {//QuestionResultForm.Caption:=inttostr(ResultQ);}
end;
procedure formResize(Sender: PObj);
begin
 {Button2.Top := Form.ClientHeight - Button2.Height - 10;
 ListView1.Height := Button2.Top - ListView1.Top - 8;}
pb1.Width:=EditQst.Width - 70;
pb1.Height:=EditQst.Height - 70;

pb.Width:=EditQst.Width - 70;
pb.Height:=EditQst.Height - 70;

QuestionCheckList.Width := EditQst.Width -162;
QuestionCheckList.Height:=EditQst.Height-174;

//QuestionCheckList.top:=
B1.Top := EditQst.ClientHeight - B1.Height - 10;
B2.Top := EditQst.ClientHeight - B2.Height - 10;

EB1.Width := EditQst.Width - 218;
//QuestionCheckList.Width:=QuestionCheckList.Width+150;
end;
function MoveSize(dummy:pointer;var Msg: tagMSG;var Rslt: Integer): Boolean;
begin
      Result := False;
    if (Msg.message = WM_MOVE) or (Msg.message = WM_SIZE) then begin
                               GetWindowRect(EditQst.Handle, SavedPos);
                                                      IsSaved := true;
                                                             end;
end;
procedure EB1_Change(Sender: PObj);
var LenOfEB:integer;//Длина вопроса 254 символов
    LeftPartOfQ:String;//Левая часть вопроса 106 символов
    RightPartOfQ:String;//Правая часть вопроса 106 символов
begin //
if CopyTail( AnsiLowerCase(EB1.Text),3)='jpg' then exit;

LenOfEB:= length(EB1.Text);
if LenOfEB>219 then Begin

LeftPartOfQ:=Copy(EB1.Text,1,106);
//Form.Caption:=LeftPartOfQ;
RightPartOfQ:= CopyEnd(EB1.Text,LenOfEB-106);
//Form.Caption:=RightPartOfQ;
EB1.Text:=LeftPartOfQ+' ... '+RightPartOfQ;
                      End
end;
procedure DesrtoyEditQst(DummySelf,Sender: PControl);
Begin
toolbar2.TBButtonEnabled[0]:=True
end;
//Окно для формы Редактирования
procedure Edit(Sender:pcontrol);
begin
toolbar2.TBButtonEnabled[0]:=False;
if not IsSaved then
EditQst:=NewForm(QRez,'Редактирование вопроса').SetSize( 496,305  ).SetPosition( 327, 248 ) else
EditQst:=NewForm(QRez,'Редактирование вопроса').SetSize(SavedPos.Right - SavedPos.Left, SavedPos.Bottom - SavedPos.Top).SetPosition( SavedPos.Left, SavedPos.Top );
EditQst.Color := TColor(clBtnface);
EditQst.Style := Form.Style and not (WS_MINIMIZEBOX or WS_MAXIMIZEBOX);//отключаем кнопку раскрыть и минимизировать
EditQst.Font.FontName := 'MS Sans Serif';
EditQst.Font.FontCharset := 0;
EditQst.Tag:=2; //HINT
EditQst.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));
EditQst.OnResize:=TonEvent(MakeMethod(nil,@formResize));
EditQst.OnMessage:=TOnMessage(MakeMethod(nil,@MoveSize));
 PicStream := NewMemoryStream; //создаем поток для изображения
 // переводим данные из ресурса в поток
 Resource2Stream(PicStream,HInstance,'LOGOTIP',RT_RCDATA);
 //Указываем с какой позиции у нас будут читаться данные
 PicStream.Position := 0;
 gif := NewGif;
 gif.LoadFromStream(PicStream);

 PB := NewPaintBox(EditQst).SetSize(362, 238 );
 PB.OnPaint := TOnPaint( MakeMethod( nil, @DrawPaint ) );
{ PB.Width :=  gif.Width ;
 PB.Height:=  gif.Height; }
 PB.SetPosition(0,0);
 PB1 := NewPaintBox(EditQst ).SetPosition(133, 0 ).SetSize(362, 238 );
 PB1.Color := TColor(clWhite);
 PB1.Tag:=2; //HINT
 PB1.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));

 L1 := NewLabel( PB1, 'Вопрос:' ).SetPosition( 12, 23 ).SetSize( 50, 0 );
 L1.Font.Color := TColor(clblue);
 //Ввод вопроса
 EB1 := NewEditBox( PB1, [eomultiline,eoNoHScroll] ).SetPosition( 68, 18).SetSize( 282,40);
 EB1.Color := clWindow;
 EB1.Tag:=5; //HINT
 EB1.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));
//Some new Event for long Questions more than 255
 EB1.OnChange:=TonEvent(MakeMethod(nil,@EB1_Change));
 
 L2 := NewLabel( PB1, 'Ответы:' ).SetPosition( 8, 73 ).SetSize( 54, 0 );
 L2.Font.Color := TColor(clblue);
   {$R Form1_BitBtn2.res}
Bt2 := NewBitBtn( PB1, '+ Ответ', [  ], glyphLeft, LoadBmp( hInstance, 'BITBTN2_BITMAP', PB1 ), 1 ).SetPosition( 70, 72 ).SetSize( 84, 22 );
Bt2.Color := TColor(clBtnFace);
Bt2.TextShiftX := 1;
Bt2.TextShiftY := 1;
Bt2.OnClick:=TonEvent(MakeMethod(nil,@Bt2click));
Bt2.Tag:=6; //HINT
Bt2.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));

 {$R Form1_BitBtn1.res}
Bt1 := NewBitBtn( PB1, 'Удалить', [  ], glyphLeft, LoadBmp( hInstance, 'BITBTN1_BITMAP', PB1  ), 1 ).SetPosition( 164, 72 ).SetSize( 78, 22 );
Bt1.Color := TColor(clBtnFace);
Bt1.TextShiftX := 1;
Bt1.TextShiftY := 1;
Bt1.OnClick:=TonEvent(MakeMethod(nil,@Bt1click));
Bt1.Tag:=7; //HINT
Bt1.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));

QuestionCheckList:=newlistview(PB1,lvsDetailNoHeader,[lvoNoScroll,lvoCheckBoxes,lvoEditLabel],nil,nil,nil).SetPosition(12,102).SetSize(332,134);
QuestionCheckList.Tag:=2; //HINT
QuestionCheckList.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));

B1 :=NewButton( EditQst, '+ Вопрос' ).SetPosition( 220, 244 ).SetSize( 75, 25 );
B1.OnClick:=TonEvent(MakeMethod(nil,@DaBtn));
B1.Tag:=8; //HINT
B1.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));

B2 :=NewButton( EditQst, 'Отмена' ).SetPosition( 304, 244 ).SetSize( 75, 25 );
B2.OnClick:=TonEvent(MakeMethod(nil,@CloseBtn));
B2.Tag:=4; //HINT
B2.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));
HintWnd3:=CreateWindowEx(0,TOOLTIPS_CLASS,nil,0,CW_USEDEFAULT,CW_USEDEFAULT,CW_USEDEFAULT,CW_USEDEFAULT,EditQst.GetWindowHandle,0,HInstance,nil);
PicStream.free;
formResize(Sender);
EditQst.ShowModal;
EditQst.OnDestroy:=TOnevent(MakeMethod(nil,@DesrtoyEditQst));
EditQst.Free;
end;
procedure QuestionTreeViewSelChange(Sender:pcontrol);
var i:integer;
begin
ResultView.Clear;

{for i:=0 to PQuestion(QuestionList.Items[ QuestionList.Count-1]).ResultCount-1 do
 ResultView.LVItemAdd(PQuestion(QuestionList.Items[QuestionList.Count-1]).ResiltText[i]); }
QuestionTreeView.Cursor:=LoadCursor(0,IDC_HAND);
SendMessage(ResultView.Handle,lVM_SETTEXTCOLOR,0,LParam(clblue));
//провека на пустые поля
       index:=QuestionTreeView.TVSelected;//showmessage(int2str(index));
       for i:=0 to PQuestion(QuestionTreeView.TVItemData[index]).ResultCount-1 do begin
 if  PQuestion(QuestionTreeView.TVItemData[index]).ResiltValue[i]=true then begin
 ResultView.LVItemAdd(PQuestion(QuestionTreeView.TVItemData[index]).ResiltText[i]);
 ResultView.LVItems[i,1]:='Да';
 //ResultView.LVSetItem(i,0,PQuestion(QuestionTreeView.TVItemData[index]).ResiltText[i],2, [], 0, 0, 0);
  ResultView.LVItemImageIndex [i]:=2;
            end else begin
            ResultView.LVItemAdd(PQuestion(QuestionTreeView.TVItemData[index]).ResiltText[i]);
 ResultView.LVItems[i,1]:='Нет';
 ResultView.LVItemImageIndex [i]:=1;
// ResultView.LVSetItem(i,0,PQuestion(QuestionTreeView.TVItemData[index]).ResiltText[i],1, [], 0, 0, 0);
                      end;
            end;
end;
procedure SaveFile(Sender: PControl);
var
 fs:PStream;
 i,Count:Integer;
 Str:String[5];
begin
//showmessage('save something')
//Создаю новый файл. Если он уже существовал, то его
 //содержимое будет уничтожено

 fs:=NewWriteFileStream( Dialog.Filename );
 //Сохраняю в начале файла текст "Тест", чтобы по нему потом
 //определить к чему относиться данный файл.
 Str:='Тест';
 fs.write(Str, SizeOf(Str));
   //Записать имя проекта
   ProjectName:=QRez.Caption;
   fs.write(ProjectName, sizeof(ProjectName));
   try
   Count:=QuestionList.Count;
    //Записать количество вопросов
    fs.write(Count, sizeof( Count));
  // for i:=0 to Count-1 do showmessage(string(QuestionList.Items[i]));
  //Запускаю цикл, в котором сохраняються все вопросы.
  for i:=0 to Count-1 do
   fs.Write(QuestionList.Items[i]^, sizeof(TQuestion));
   finally
    //Закрываю файл
    fs.Free;
   //Сохранили, чистим для повторного использования
   end;//finally end
end;
//Save окно для сохранения файла теста
procedure Save(Sender:pcontrol);
begin
   Dialog:=NewOpenSaveDialog('',FileFullPath('Project1.exe'),[]) ;
   Dialog.Filter := 'Файлы тестов|*.tst';
        Dialog.title := 'Сохранить';
        Dialog.OpenDialog := false;
          if Dialog.Execute then begin
                       assign(f,Dialog.Filename);
                             SaveFile(Sender);
                                 end else exit;
//'All files|*.*|Text files*.txt;*.1st;*.diz'
end;
//Окно для формы Редактирования
procedure EditQstn(Sender:pcontrol);
var j:integer;
begin
 if QuestionTreeView.TVSelected=0 then exit;
EditQst:=NewForm(form,'Редактирование вопроса').SetSize( 496,305  ).SetPosition( 327, 248 );
EditQst.Color := TColor(clBtnface);
EditQst.Style := Form.Style and not (WS_MINIMIZEBOX or WS_MAXIMIZEBOX);//отключаем кнопку раскрыть и минимизировать
EditQst.Font.FontName := 'MS Sans Serif';
EditQst.Font.FontCharset := 0;
EditQst.Tag:=2; //HINT
EditQst.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));
EditQst.OnResize:=TonEvent(MakeMethod(nil,@formResize));
//EditQst.StayOnTop:=true;
 PicStream := NewMemoryStream; //создаем поток для изображения
 // переводим данные из ресурса в поток
 Resource2Stream(PicStream,HInstance,'LOGOTIP',RT_RCDATA);
 //Указываем с какой позиции у нас будут читаться данные
 PicStream.Position := 0;
 gif := NewGif;
 gif.LoadFromStream(PicStream);

 PB := NewPaintBox(EditQst).SetSize(362, 238 );
 PB.OnPaint := TOnPaint( MakeMethod( nil, @DrawPaint ) );
 PB.Width :=  gif.Width ;
 PB.Height:=  gif.Height;
 PB.SetPosition(0,0);
 PB1 := NewPaintBox(EditQst ).SetPosition(133, 0 ).SetSize(362, 238 );
 PB1.Color := TColor(clWhite);
 PB1.Tag:=2; //HINT
 PB1.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));

 L1 := NewLabel( PB1, 'Вопрос:' ).SetPosition( 12, 23 ).SetSize( 50, 0 );
 L1.Font.Color := TColor(clblue);
 //Ввод вопроса
 EB1 := NewEditBox( PB1,[eomultiline,eoNoHScroll] ).SetPosition( 68, 18).SetSize( 282, 40);
 EB1.Color := clWindow;
 EB1.Tag:=5; //HINT
 EB1.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));

 L2 := NewLabel( PB1, 'Ответы:' ).SetPosition( 8, 73 ).SetSize( 54, 0 );
 L2.Font.Color := TColor(clblue);

Bt2 := NewBitBtn( PB1, 'Добавить', [  ], glyphLeft, LoadBmp( hInstance, 'BITBTN2_BITMAP', PB1 ), 1 ).SetPosition( 70, 72 ).SetSize( 84, 22 );
Bt2.Color := TColor(clBtnFace);
Bt2.TextShiftX := 1;
Bt2.TextShiftY := 1;
Bt2.OnClick:=TonEvent(MakeMethod(nil,@Bt2click));
Bt2.Tag:=6; //HINT
Bt2.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));

Bt1 := NewBitBtn( PB1, 'Удалить', [  ], glyphLeft, LoadBmp( hInstance, 'BITBTN1_BITMAP', PB1  ), 1 ).SetPosition( 164, 72 ).SetSize( 78, 22 );
Bt1.Color := TColor(clBtnFace);
Bt1.TextShiftX := 1;
Bt1.TextShiftY := 1;
Bt1.OnClick:=TonEvent(MakeMethod(nil,@Bt1click));
Bt1.Tag:=7; //HINT
Bt1.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));

QuestionCheckList:=newlistview(PB1,lvsDetailNoHeader,[lvoNoScroll,lvoCheckBoxes,lvoEditLabel],nil,nil,nil).SetPosition(12,102).SetSize(332,132);
QuestionCheckList.Tag:=2; //HINT
QuestionCheckList.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));

B1 :=NewButton( EditQst, 'Да' ).SetPosition( 216, 244 ).SetSize( 75, 25 );
B1.OnClick:=TonEvent(MakeMethod(nil,@DaBtn));
B1.Tag:=8; //HINT
B1.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));

B2 :=NewButton( EditQst, 'Отмена' ).SetPosition( 304, 244 ).SetSize( 75, 25 );
B2.OnClick:=TonEvent(MakeMethod(nil,@CloseBtn));
B2.Tag:=4; //HINT
B2.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));
HintWnd3:=CreateWindowEx(0,TOOLTIPS_CLASS,nil,0,CW_USEDEFAULT,CW_USEDEFAULT,CW_USEDEFAULT,CW_USEDEFAULT,EditQst.GetWindowHandle,0,HInstance,nil);

  if QuestionTreeView.TVSelected=0 then exit;

 index:=QuestionTreeView.TVSelected;//showmessage(int2str(index));
//заполяю EB1.text текущим вопросом
         EB1.text:=GetText(PQuestion(QuestionTreeView.TVItemData[index]).Name);
//очищаю список вариантов ответов в окне редактирования
QuestionCheckList.Clear;

//заполняю варианты ответов, если они есть
//QuestionCheckList.LVColAdd('Colum1', taLeft, (ResultView.Width - 4));
QuestionCheckList.LVColAdd('colum1',taleft,(QuestionCheckList.Width+350));

for j:=0 to  PQuestion(QuestionTreeView.TVItemData[index]).ResultCount-1 do begin
QuestionCheckList.LVItemAdd(PQuestion(QuestionTreeView.TVItemData[index]).ResiltText[j]);

if  PQuestion(QuestionTreeView.TVItemData[index]).ResiltValue[j]=true then
QuestionCheckList.LVItemStateImgIdx[j]:=2;
                                                                              end;
picstream.Free;
EditQst.ShowModal;
EditQst.OnDestroy:=TOnevent(MakeMethod(nil,@DesrtoyEditQst));
EditQst.Free;

end;

procedure OBn(Sender:pcontrol);
   var Item: Cardinal;
begin
Item:=0;//что не жаловался что не инициализированна переменная
Item := QuestionTreeView.TVItemChild[Item];k:=1;//!!!!!
     while Item <> 0 do  begin
   QuestionTreeView.TVItemText[Item]:=(int2str(k)+GetText(QuestionTreeView.TVItemText[Item]));
                             k:=k+1;
   Item := QuestionTreeView.TVItemNext[Item];
                         end;
end;
procedure Bt_No_Click;
begin
  FormGetFromTo.close;
end;
procedure Load;
var  fs:PStream;
 i, Count:Integer;
 Str:String[5];
 NewQuest:PQuestion;
begin
QAddList.Clear;
fs:=NewReadFileStream(a[0]+'\'+a[cur_i]);   //Dialog.Filename
//Перейти в начало файла и прочитать заголовок
 fs.Seek( 0, spBegin );
 fs.read(Str, SizeOf(Str));  
if Str='Тест' then
  begin
  //Прочитать имя проекта
  fs.Read(ProjectName, sizeof(ProjectName));
  //FormGetFromTo.StatusText[0]:=pchar('Из теста: '+ProjectName);
  fs.Read(Count, sizeof(Count)); //читаю общее количество вопсросов в загруженном тесте!
  //LabelNum.Caption:=Int2Str(Count);
  //QRez.Caption:=ProjectName;
    //Запустить цикл чтения вопросов
    for  i:=0 to Count-1  do
     begin
      //Создаю новую структуру в памяти для вопроса
      NewQuest:=New(PQuestion);
      //Читаю структуру
      fs.Read(NewQuest^, sizeof(TQuestion));
        //showmessage(int2str(k));
   NewQuest.Name:=GetText(NewQuest.Name);//showmessage(NewQuest.Name);
      //Добавляю структуру в контейнер
      QAddList.Add(NewQuest);
     end;
  end;
    //Закрываю файл
    fs.Free;
  //FormGetFromTo.Caption:=Int2Str(QAddList.Count);
end;
procedure PreLoadInfo;
var  fs:PStream;
 Count:Integer;
 Str:String[5];
begin
fs:=NewReadFileStream(  a[0]+'\'+a[cur_i]  );
//Перейти в начало файла и прочитать заголовок
 fs.Seek( 0, spBegin );
 fs.read(Str, SizeOf(Str));  
if Str='Тест' then
  begin
  //Прочитать имя проекта
  fs.Read(ProjectName, sizeof(ProjectName));
  FormGetFromTo.StatusText[0]:=pchar('Из теста: '+ProjectName+' 1 -й из серии ');
  fs.Read(Count, sizeof(Count)); //читаю общее количество вопсросов в загруженном тесте!
  LabelNum.Caption:=Int2Str(Count);
     end;
    //Закрываю файл
    fs.Free;
end;
procedure Bt_Da_OnClick;//Запуск добавления вопросов из другого теста

var Q_from:integer;   //начальный номер вопроса
    Q_To:integer;    //конечный номер вопроса
    i:Integer;//для итерации списка
    jAllFiles:Integer;
begin //msgok(' в процессе ')
//------------------------------------------

for jAllFiles := cur_i to CountOfFiles do
             Begin
QAddList.Clear;
Load;

FormGetFromTo.Caption:='Добавление вопросов из другого теста';


Q_from:= Str2Int( EditFrom.Text );
Q_from:=Q_from-1;//Коррекция так как нумерация в QAddList идёт с 0
Q_To:= Str2Int( EditTo.Text );
Q_To:= Q_To-1;//Коррекция так как нумерация в QAddList идёт с 0
if Q_from<=Q_To then
begin
for I := Q_from to Q_To do begin
PQuestion(QAddList.Items[I]).Name:=int2str(k)+PQuestion(QAddList.Items[I]).Name;
QuestionList.Add(QAddList.Items[I]);
//Count:=QuestionList.Count; //Обновляем количество вопросов
      //Создаю новый элемент в дереве
      //Создаю новую структуру в памяти для вопроса

with QuestionTreeView^ do begin
 j:=TVInsert( 0, 0,int2str(k)+GetText(PQuestion(QuestionList.Items[k-1]).Name));

 TVItemData[j]:=QuestionList.Items[k-1];
  Font.FontStyle:=[fsunderline];
                           end;
////     // num:=num+1; //переход к следующему номеру вопроса
                        k:=k+1;
                           end;
 FormGetFromTo.Close
end
else
begin
FormGetFromTo.Caption:='Начальный номер вопроса > Конечного номера вопроса';
exit
end; //End of Else }
                     inc(cur_i);//Переход к следующему файлу
                      End;
//=============================================
// msgok( 'Добавляем вопросы из теста '+#13#10+
// 'Q_from = '+Int2Str(Q_from)+#13#10+
// 'Q_To = '+Int2Str(Q_To)+#13#10+
// 'Всего вопросов = '+Int2Str(Q_count) )
 //--------------------------------------------

end;
procedure EditBox1Char(DummySelf, Sender: PControl ; var Key: Char;  Shift: DWORD);
begin
if not( key in[#8,'0'..'9','.',','])then key:=#0;
end;
//procedure ChBoxClick(Dummy: Pointer;Sender:pControl);
//begin
//   DataWasFixed := not DataWasFixed;
//   EditFromText := EditFrom.Text;
//   EditToText   := EditTo.Text;
//end;
procedure OneToolButton1Click(Sender: PControl; BtnID: Integer);
begin
   DataWasFixed := not DataWasFixed;
   case DataWasFixed of
     true:
               Begin //true
               OneTool.TBButtonImage[0] := 1;

              EditFrom.Perform(EM_SETREADONLY, 1, 0);
              EditFrom.Style := EditFrom.Style or ES_READONLY; // Рефреш стилей
              EditTo.Perform(EM_SETREADONLY, 1, 0);
              EditTo.Style := EditTo.Style and (not ES_READONLY); // Рефреш стилей
            //  Edit1Box.Text := 'Read only';

               End;
     false:
             Begin //false
          OneTool.TBButtonImage[0] := 0;

            EditFrom.Perform(EM_SETREADONLY, 0, 0);
            EditFrom.Style := EditFrom.Style and (not ES_READONLY); // Рефреш стилей
            EditTo.Perform(EM_SETREADONLY, 0, 0);
            EditTo.Style := EditTo.Style and (not ES_READONLY); // Рефреш стилей
            //Edit1Box.Text := 'Editable';

              End;
   end;
   EditFromText := EditFrom.Text;
   EditToText   := EditTo.Text;
end;

Procedure AddFromAnotherTest;
var s: String;//local for separating filepuths
begin
   Dialog:=NewOpenSaveDialog('',FileFullPath('Project1.exe'),[ OSFileMustExist, OSHideReadonly, OSAllowMultiSelect, OSOverwritePrompt, OSPathMustExist ] ) ;
   Dialog.Filter := 'Файлы тестов|*.tst';
        Dialog.title := 'Открыть';
        Dialog.OpenDialog := true;
          if Dialog.Execute then begin
s:=Dialog.Filename;
CountOfFiles:=-1;
while s <> '' do
                   begin
                         inc(CountOfFiles);
                         a[CountOfFiles]:=Trim( Parse( s, #13 ) );
                         s := Trim( s );
                         
                    end;
                                 end else
                                 begin
                                // msgok('Отмена');
                                // toolbar1.TBButtonEnabled[0]:=True;
                                 exit; 
                                 end;
//  assign(f,Dialog.Filename);
//=====================================================================
 FormGetFromTo:=NewForm(QRez,'Добавление вопросов из другого теста').SetclientSize( 300,80 ).Tabulate;
 FormGetFromTo.CenterOnParent;
 FormGetFromTo.Font.Color := clBlue;
 FormGetFromTo.Color := TColor(clBtnface);
 FormGetFromTo.Style := QRez.Style and not (WS_MINIMIZEBOX or WS_MAXIMIZEBOX);//отключаем кнопку раскрыть и минимизировать
 //Set_Pic_Form.StayOnTop:= True;
 FormGetFromTo.Font.FontName := 'MS Sans Serif';
 FormGetFromTo.Font.FontCharset := 0;
 //FormGetFromTo.OnClose:=TOnEventAccept(M
 //Form.Add2AutoFree(FormGetFromTo);
 Panel_Include := NewPanel( FormGetFromTo ,esNone ).placeunder.SetSize( 0, 74 ).SetAlign (caTop );
 //Panel_Include.Color:=clAqua;
 GroupBoxGetFrom:= NewGroupBox(Panel_Include, '' ).SetPosition(64,-4).SetSize(138, 42 );
 //GroupBoxGetFrom.Color:= clFuchsia;
 LabelFrom:= NewLabel( GroupBoxGetFrom, 'C' ).SetSize(8, 18 ).SetPosition(10,16);//PlaceRight.AutoSize(true);
 EditFrom := NewEditBox( GroupBoxGetFrom, [  ] ).SetSize( 35, 25 ).SetPosition(25,13);//PlaceRight
 //*************************1***********************************
 if DataWasFixed then EditFrom.Text:=EditFromText else  EditFrom.Text := '1';
 //*************************************************************
 EditFrom.Color :=TColor(clWindow);
 LabelTo:= NewLabel( GroupBoxGetFrom, 'До' ).SetSize( 16, 20 ).SetPosition(69,16);//.PlaceRight.AutoSize(true);
 EditTo := NewEditBox( GroupBoxGetFrom, [  ] ).SetSize( 38, 25 ).SetPosition(91,13);// .PlaceRight
 //*************************2**********************************
 if DataWasFixed then EditTo.Text := EditToText else EditTo.Text := '20';
 //***********************************************************
 OneTool := NewToolbar( Panel_Include,caNone, [tboFlat],0, [ '' ], [ 0] ).SetPosition(196,18).SetSize(16,16 );
 OneTool.TBAddBitmap( LoadMappedBitmapEx( OneTool , hInstance, 'OneTool', [ clFuchsia, Color2RGB( clBtnFace ) ] ) );
 OneTool.TBBtnImgWidth := 16;
 //OneTool.Color:=clLime;
 OneTool.TBAssignEvents( 0, [ TOnToolbarButtonClick(MakeMethod(nil,@OneToolButton1Click)) ] );

 EditTo.Color := TColor(clWindow);

 EditFrom.Font.FontName:='TimesNewRoman';
 EditFrom.Font.FontHeight:=-14;
 EditTo.Font.FontName:='TimesNewRoman';
 EditTo.Font.FontHeight:=-14;

 LabelFrom.Font.FontHeight:=-14;
 LabelTo.Font.FontHeight:=-14;

 EditFrom.OnChar:=TOnChar(MakeMethod(nil,@EditBox1Char));
 EditTo.OnChar:=TOnChar(MakeMethod(nil,@EditBox1Char));
 Bt_Da:=NewButton( Panel_Include, 'Да' ).placedown.SetSize( 75, 25 );
 Bt_Da.OnClick:=TonEvent(MakeMethod(nil,@Bt_Da_OnClick));
 Bt_No:=NewButton( Panel_Include, 'Отмена' ).PlaceRight.SetSize( 75, 25 );
 Bt_No.OnClick:=TonEvent(MakeMethod(nil,@Bt_No_Click));
  Bt_Da.Left:= 55;
  Bt_No.Left:= 135;

  Bt_Da.Top:= 45;
  Bt_No.Top:= 45;

  LabelInfo:= NewLabel( Panel_Include, 'Кол-во'+#13#10+'вопросов' ).SetPosition(0,0).SetSize( 63, 32 );//Autosize(true);
  LabelInfo.WordWrap:=true;
  //LabelInfo.Color:=clSilver;
  LabelIz:= NewLabel( Panel_Include, 'Из').SetPosition(203,0).Autosize(true);
  LabelNum:= NewLabel( Panel_Include, '').SetPosition(225,0).SetSize( 72,44 );//.Autosize(true);
  LabelNum.Font.FontName:='TimesNewRoman';
  LabelNum.Font.FontHeight:=-20;
  LabelNum.BringToFront;
  //LabelNum.Color:=clPurple;
  //ChBox_Fixe_Data:=NewCheckBox(Panel_Include,'').SetPosition(3,60).SetSize(15, 14 );
  //ChBox_Fixe_Data.OnClick := TOnEvent(MakeMethod(nil, @ChBoxClick));
  if DataWasFixed then
  begin
    OneTool.TBButtonImage[0] := 1;
    EditFrom.Perform(EM_SETREADONLY, 1, 0);
    EditFrom.Style := EditFrom.Style or ES_READONLY; // Рефреш стилей
    EditTo.Perform(EM_SETREADONLY, 1, 0);
    EditTo.Style := EditTo.Style and (not ES_READONLY); // Рефреш стилей
  //  Edit1Box.Text := 'Read only';
  end;
  //ChBox_Fixe_Data.Color:=clFuchsia;
//  Label_Fixe_Data:= NewLabel( Panel_Include, 'Заполнить значения С и До' ).SetPosition(20,60).SetSize( 172,25 );
//  Label_Fixe_Data.Font.FontName:='TimesNewRoman';
//  Label_Fixe_Data.Font.FontHeight:=-12;
//  Label_Fixe_Data.Font.Color := clblack;
  //Label_Fixe_Data.Color:=clMaroon;
  FormGetFromTo.StatusText[0]:=pchar('');
  FormGetFromTo.Caption:=int2str(CountOfFiles);
  FormGetFromTo.Add2AutoFree(Dialog );
  cur_i:= 1; //всегда с единицы!
  // PreLoad Action
  PreLoadInfo;
end;
procedure DoWorkToolBar2(Sender:pcontrol);
 begin
    case toolbar2.CurIndex of
     0:begin Edit(Sender);IsSaved:=true;end;
    1://EditQstn
     EditQstn(Sender);
     2:begin {DeleteQstn} //CurIndex
     //showmessage(int2str(QuestionList.Count));
     if QuestionTreeView.TVSelected=0 then exit;
 if MessageBoxA(0,pchar('Вы действительно хотите удалить - '+QuestionTreeView.TVItemText[QuestionTreeView.TVSelected]),'Внимание!!!',MB_OKCANCEL+MB_ICONQUESTION)=IDCANCEL then exit;
         QuestionList.Delete(str2int(GetText(QuestionTreeView.TVItemText[QuestionTreeView.TVSelected])));// QuestionList.Delete(2); исправлено:)
         QuestionTreeView.TVDelete(QuestionTreeView.TVSelected );
       ResultView.Clear;
      if QuestionTreeView.TVRoot=0 then exit;
          OBn(Sender);
       QuestionTreeViewSelChange(Sender);
     end;
     3:Save(Sender);{Save}
     4:AddFromAnotherTest;//Msgok('Qn');
     5:Begin {Exit}
     toolbar1.TBButtonEnabled[0]:=True;
     toolbar1.TBButtonEnabled[1]:=True;
     toolbar1.TBButtonEnabled[4]:=True;
     toolbar1.TBButtonEnabled[6]:=True;
     if QRez <> nil then QRez.Close;
     form.Show
      end;
     6:Begin {Exit}
     //msgok('');
     toolbar1.TBButtonEnabled[0]:=True;
     if QRez <> nil then QRez.Close;
     form.Show
      end;

 end;{case}
end;
//MessageBox(Form.Handle, PChar(SysErrorMessage(GetLastError)),'error!', 0);

procedure QRezDestroy(DummySelf,Sender: PControl);
begin
 QuestionList.Clear;
 toolbar1.TBButtonEnabled[0]:=True;
 //msgok(' ');
end;
//Окно для формы Вопрос-Результат
procedure QRezchildform(Sender:pcontrol);
begin   //При создании теста
QRez:=NewForm(form,'тест "Вопрос-Варианты ответов"').SetClientSize( 396,255  ).SetPosition( 367, 248 );
//QRez.Style := Form.Style and not (WS_MAXIMIZEBOX);//отключаем кнопку раскрыть и минимизировать
//QRez.Style := WS_CHILD; form.Show;
QRez.Font.FontName := 'MS Sans Serif';
QRez.Font.FontCharset := 0;

Toolbar2 := NewToolbar( QRez, caTop, [], LoadMappedBitmapEx(Toolbar2, hInstance, 'FORM1_TBBMP5002', [ clFuchsia, Color2RGB( clBtnFace ) ] ), [ '', '', '', '', '-', '' ], [ 0, 1, 2, 3, -2, 4 ] ).SetAlign ( caTop );
 Toolbar2.OnTBClick:=TonEvent(MakeMethod(nil,@DoWorkToolBar2));
 ToolbarSetTooltips( Toolbar2,Toolbar2.TBIndex2Item( 0 ), [ 'Новый', 'редак-ть', 'Удалить', 'Сохранить', '','Выход' ] );

ImageList3 := NewImageList(  QRez );
ImageList3.Colors := ilcColor24;
ImageList3.ImgWidth := 16;
ImageList3.ImgHeight := 16;
{$R Form1_ImageList3.res}
ImageList3.AddMasked( LoadBmp( hInstance, 'FORM1_IMAGELIST3', ImageList3 ), clFuchsia );
QuestionTreeView := NewTreeView( QRez, [tvoLinesRoot,tvoDragDrop ], ImageList3, nil ).SetAlign(caLeft);//SetPosition(2, 34 ).SetSize( 150,246);{.SetAlign ( caLeft )}
QuestionTreeView.Color := TColor(clWindow);
//QuestionTreeView.OnMouseMove := TOnMouse(MakeMethod(nil,@TVMouseMove));
//QuestionTreeView.OnMouseUp := TOnMouse(MakeMethod(nil,@TVMouseUp));
//QuestionTreeView.OnTVBeginDrag :=TOnTVBeginDrag(MakeMethod(nil,@TVTVBeginDrag));

 SendMessage(QuestionTreeView.Handle,TVM_SETTEXTCOLOR,0,LParam(clblue));
QuestionTreeView.OnSelChange:=TonEvent(MakeMethod(nil,@QuestionTreeViewSelChange));
//ResultView := NewListView( QRez, lvsDetailNoHeader, [ lvoGridLines, lvoCheckBoxes ,lvonoscroll], nil, nil, nil ).SetPosition(154, 34 ).SetSize( 248,246 );//.AutoSize(true);
  Splitter1 := NewSplitter( QRez, 10,10 );
  Splitter1.Color:=clBtnFace;
 ResultView := NewListView( QRez, lvsDetail, [lvoGridLines],ImageList3, nil, nil ).SetAlign(caClient);//SetPosition(154, 34 ).SetSize( 248,246 );
    ResultView.LVColAdd( 'Вариант ответа', taLeft, 120);
    ResultView.LVColAdd( 'Верно?', taLeft,60);
ResultView.Tag:=2;//HINT 0
ResultView.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));
     //ResultView.ImageListNormal := ImageList3;?
     SendMessage(QuestionTreeView.Handle,lVM_SETTEXTCOLOR,0,LParam(clblue));
QRez.Caption:=ProjectName;//QRez.Caption+' : '+
//QRez.WindowState := wsMaximized;
QRez.ShowModal;
QRez.OnDestroy:=TOnevent(MakeMethod(nil,@QRezDestroy));
QRez.Free;
end;
procedure DaClickBttn(Dummy:pointer;Sender:PControl; var mouse:TMouseEventData);
begin
//Создание нового теста
 if (EditBox1.text='')then exit;
//if (ComboBox1.Items[ComboBox1.CurIndex ]<> 'Вопрос-варианты ответа')then exit;
ProjectName:=EditBox1.Text; NewWizard.Hide;
QRezchildform(Sender);
NewWizard.ModalResult := -1;
end;
procedure QRezReSize(Sender: PControl);
begin

// Msgok(' It'+#39+'s processed');
// if QRez.WindowState = wsMaximized then

 QuestionTreeView.Width:= QRez.Width div 2;
// QRez.Update;
// QRez.Invalidate;
// Msgok(' Must finished ');
end;
//QRez!!!!!!!!
procedure LoadFile(Sender: PControl);
var
 fs:PStream;
 i, Count:Integer;
 Str:String[5];
 NewQuest:PQuestion;
begin
 QuestionList.Clear;
 //Открыть файл для чтения
 fs:=NewReadFileStream( Dialog.Filename );

 //Перейти в начало файла и прочитать заголовок
 fs.Seek( 0, spBegin );
 fs.read(Str, SizeOf(Str));

 //Если заголовок равен тексу "Тест", значит это "вопрос-
 //варианты ответов".
 if Str='Тест' then
  begin
   //Создать новое окно теста  После при Загрузке теста
   QRez:=NewForm(form,'тест "Вопрос-Варианты ответов"').SetClientSize( 396,277  ).SetPosition( 367, 248 );

QRez.Font.FontName := 'MS Sans Serif';
QRez.Font.FontCharset := 0;

QRez.OnResize := TonEvent(MakeMethod(nil,@QRezReSize)); //OnMaximize

Toolbar2 := NewToolbar( QRez, caTop, [], LoadMappedBitmapEx( Toolbar2, hInstance, 'FORM1_TOOLBAREXST',
 [ clFuchsia, Color2RGB( clBtnFace ) ] ), [ '', '', '', '',(*Qn*)'', '-', '' ], [ 0, 1, 2, 3, 4, -2, 5 ] ).SetAlign ( caTop );
 Toolbar2.OnTBClick:=TonEvent(MakeMethod(nil,@DoWorkToolBar2));
 ToolbarSetTooltips( Toolbar2,Toolbar2.TBIndex2Item( 0 ), [ 'Новый', 'редак-ть', 'Удалить', 'Сохранить','Добавить вопросы из другого теста', '','Выход' ] );
//Splitter1 := NewSplitter( QRez, 0,0 ).SetPosition(0, 0 ).SetSize( 3, 0 );

ImageList3 := NewImageList(  QRez );
ImageList3.Colors := ilcColor24;
ImageList3.ImgWidth := 16;
ImageList3.ImgHeight := 16;
ImageList3.AddMasked( LoadBmp( hInstance, 'FORM1_IMAGELIST3', ImageList3 ), clFuchsia );
QuestionTreeView := NewTreeView( QRez, [tvoLinesRoot, tvoDragDrop ], ImageList3, nil ).SetAlign(caLeft);//SetPosition(2, 34 ).SetSize( 150,246);{.SetAlign ( caLeft )}
QuestionTreeView.Color := TColor(clWindow);
//QuestionTreeView.OnMouseMove := TOnMouse(MakeMethod(nil,@TVMouseMove));
//QuestionTreeView.OnMouseUp := TOnMouse(MakeMethod(nil,@TVMouseUp));
//QuestionTreeView.OnTVBeginDrag :=TOnTVBeginDrag(MakeMethod(nil,@TVTVBeginDrag));
 SendMessage(QuestionTreeView.Handle,TVM_SETTEXTCOLOR,0,LParam(clblue));
 QuestionTreeView.OnSelChange:=TonEvent(MakeMethod(nil,@QuestionTreeViewSelChange));
Splitter1 := NewSplitter( QRez, 10,10 );
Splitter1.Color:=clBtnFace;
ResultView := NewListView( QRez, lvsDetail, [lvoGridLines], ImageList3, nil, nil ).SetAlign(caClient);//SetPosition(154, 34 ).SetSize( 248,246 );
    //Result.ListView1.LVBkColor := clBtnFace;
    ResultView.LVColAdd( 'Вариант ответа', taLeft, 120);
    ResultView.LVColAdd( 'Верно?', taLeft,60);
//QRez.WindowState := wsMaximized;
     k:=1; //!!!
   //Прочитать имя проекта
   fs.Read(ProjectName, sizeof(ProjectName));
  QRez.Caption:=ProjectName;

   try
    //Прочитать количество вопросов
    fs.Read(Count, sizeof(Count));
    //Запустить цикл чтения вопросов
    for i:=0 to Count-1 do
     begin
      //Создаю новую структуру в памяти для вопроса
      NewQuest:=New(PQuestion);
      //Читаю структуру
      fs.Read(NewQuest^, sizeof(TQuestion));
        //showmessage(int2str(k));
 if BooleanDefNum then  NewQuest.Name:=(int2str(k)+GetText(NewQuest.Name));//showmessage(NewQuest.Name);
 if BooleanAltNum then  NewQuest.Name:=(SLNum.Items[k]+GetText(NewQuest.Name));
 if BooleanNoNum then   NewQuest.Name:= Trim(GetText(NewQuest.Name));
 if BooleanAsIs then    NewQuest.Name:= NewQuest.Name;
 
      //Добавляю структуру в контейнер
      QuestionList.Add(NewQuest); k:=k+1;

      //Создаю новый элемент в дереве
 with QuestionTreeView^ do begin
 j:=TVInsert( 0, 0,NewQuest.Name);

 TVItemData[j]:=NewQuest;
  Font.FontStyle:=[fsunderline];
                           end;
     end;
   finally
    //Закрываю файл
    fs.Free;
    //
    //QRez.ShowModal;
    //QRez.hide;//???
   end; //end of finally
    QRez.ShowModal;
    QRez.OnDestroy:=TOnevent(MakeMethod(nil,@QRezDestroy));
    QRez.free;
  end;
end;
procedure LoadFile2(Sender: PControl);
var
 fs:PStream;
 i, Count:Integer;
 Str:String[5];
 NewQuest:PQuestion;
begin
 QuestionList.Clear;
 //Открыть файл для чтения
 fs:=NewReadFileStream( Dialog.Filename );

 //Перейти в начало файла и прочитать заголовок
 fs.Seek( 0, spBegin );
 fs.read(Str, SizeOf(Str));

 //Если заголовок равен тексу "Тест", значит это "вопрос-
 //варианты ответов".
 if Str='Тест' then
  begin
   //Создать новое окно теста  После при Загрузке теста
   QRez:=NewForm(form,'тест "Вопрос-Варианты ответов"').SetClientSize( 396,277  ).SetPosition( 367, 248 );
//QRez.Style := Form.Style and not (WS_MAXIMIZEBOX);//отключаем кнопку раскрыть и минимизировать
//QRez.Style := WS_CHILD; form.Show;
QRez.Font.FontName := 'MS Sans Serif';
QRez.Font.FontCharset := 0;

Toolbar2 := NewToolbar( QRez, caTop, [], LoadMappedBitmapEx( Toolbar2, hInstance, 'FORM1_TBBMP5002', [ clFuchsia, Color2RGB( clBtnFace ) ] ), [ '', '', '', '', '-', '' ], [ 0, 1, 2, 3, -2, 4 ] ).SetAlign ( caTop );
 Toolbar2.OnTBClick:=TonEvent(MakeMethod(nil,@DoWorkToolBar2));
//Splitter1 := NewSplitter( QRez, 0,0 ).SetPosition(0, 0 ).SetSize( 3, 0 );

ImageList3 := NewImageList(  QRez );
ImageList3.Colors := ilcColor24;
ImageList3.ImgWidth := 16;
ImageList3.ImgHeight := 16;
ImageList3.AddMasked( LoadBmp( hInstance, 'FORM1_IMAGELIST3', ImageList3 ), clFuchsia );
QuestionTreeView := NewTreeView( QRez, [tvoLinesRoot, tvoDragDrop ], ImageList3, nil ).SetAlign(caLeft);//SetPosition(2, 34 ).SetSize( 150,246);{.SetAlign ( caLeft )}
QuestionTreeView.Color := TColor(clWindow);
//QuestionTreeView.OnMouseMove := TOnMouse(MakeMethod(nil,@TVMouseMove));
//QuestionTreeView.OnMouseUp := TOnMouse(MakeMethod(nil,@TVMouseUp));
//QuestionTreeView.OnTVBeginDrag :=TOnTVBeginDrag(MakeMethod(nil,@TVTVBeginDrag));
 SendMessage(QuestionTreeView.Handle,TVM_SETTEXTCOLOR,0,LParam(clblue));
 QuestionTreeView.OnSelChange:=TonEvent(MakeMethod(nil,@QuestionTreeViewSelChange));
Splitter1 := NewSplitter( QRez, 10,10 );
Splitter1.Color:=clBtnFace;
ResultView := NewListView( QRez, lvsDetail, [lvoGridLines], ImageList3, nil, nil ).SetAlign(caClient);//SetPosition(154, 34 ).SetSize( 248,246 );
    //Result.ListView1.LVBkColor := clBtnFace;
    ResultView.LVColAdd( 'Вариант ответа', taLeft, 120);
    ResultView.LVColAdd( 'Верно?', taLeft,60);
//QRez.WindowState := wsMaximized;
     k:=1;//!!!
   //Прочитать имя проекта
   fs.Read(ProjectName, sizeof(ProjectName));
  QRez.Caption:=ProjectName;

   try
    //Прочитать количество вопросов
    fs.Read(Count, sizeof(Count));

    //Запустить цикл чтения вопросов
    for i:=0 to Count-1 do
     begin
      //Создаю новую структуру в памяти для вопроса
      NewQuest:=New(PQuestion);
      //Читаю структуру
      fs.Read(NewQuest^, sizeof(TQuestion));
        //showmessage(int2str(k))
   NewQuest.Name:=(int2str(k)+GetText(NewQuest.Name));//showmessage(NewQuest.Name);
      //Добавляю структуру в контейнер
      QuestionList.Add(NewQuest); k:=k+1;

      //Создаю новый элемент в дереве
 with QuestionTreeView^ do begin
 j:=TVInsert( 0, 0,NewQuest.Name);

 TVItemData[j]:=NewQuest;
  Font.FontStyle:=[fsunderline];
                           end;
     end;
   finally
    //Закрываю файл
    fs.Free;
  end;
  end;
end;
procedure LoadFileNew(Sender: PControl);
var
 fs:PStream;
 i, Count:Integer;
 Str:String[5];
 NewQuest:PQuestion;
begin
 QuestionList.Clear;
 //Открыть файл для чтения
 fs:=NewReadFileStream( Dialog.Filename );

 //Перейти в начало файла и прочитать заголовок
 fs.Seek( 0, spBegin );
 fs.read(Str, SizeOf(Str));

 //Если заголовок равен тексу "Тест", значит это "вопрос-
 //варианты ответов".
 if Str='Тест' then
  begin
   //Создать новое окно теста  После при Загрузке теста
   QRez:=NewForm(form,'тест "Вопрос-Варианты ответов"').SetClientSize( 396,277  ).SetPosition( 367, 248 );
//QRez.Style := Form.Style and not (WS_MAXIMIZEBOX);//отключаем кнопку раскрыть и минимизировать
//QRez.Style := WS_CHILD; form.Show;
QRez.Font.FontName := 'MS Sans Serif';
QRez.Font.FontCharset := 0;

Toolbar2 := NewToolbar( QRez, caTop, [], LoadMappedBitmapEx( Toolbar2, hInstance, 'FORM1_TBBMP5002', [ clFuchsia, Color2RGB( clBtnFace ) ] ), [ '', '', '', '', '-', '' ], [ 0, 1, 2, 3, -2, 4 ] ).SetAlign ( caTop );
 Toolbar2.OnTBClick:=TonEvent(MakeMethod(nil,@DoWorkToolBar2));
//Splitter1 := NewSplitter( QRez, 0,0 ).SetPosition(0, 0 ).SetSize( 3, 0 );

ImageList3 := NewImageList(  QRez );
ImageList3.Colors := ilcColor24;
ImageList3.ImgWidth := 16;
ImageList3.ImgHeight := 16;
ImageList3.AddMasked( LoadBmp( hInstance, 'FORM1_IMAGELIST3', ImageList3 ), clFuchsia );
QuestionTreeView := NewTreeView( QRez, [tvoLinesRoot, tvoDragDrop ], ImageList3, nil ).SetAlign(caLeft);//SetPosition(2, 34 ).SetSize( 150,246);{.SetAlign ( caLeft )}
QuestionTreeView.Color := TColor(clWindow);
//QuestionTreeView.OnMouseMove := TOnMouse(MakeMethod(nil,@TVMouseMove));
//QuestionTreeView.OnMouseUp := TOnMouse(MakeMethod(nil,@TVMouseUp));
//QuestionTreeView.OnTVBeginDrag :=TOnTVBeginDrag(MakeMethod(nil,@TVTVBeginDrag));
 SendMessage(QuestionTreeView.Handle,TVM_SETTEXTCOLOR,0,LParam(clblue));
 QuestionTreeView.OnSelChange:=TonEvent(MakeMethod(nil,@QuestionTreeViewSelChange));
Splitter1 := NewSplitter( QRez, 10,10 );
Splitter1.Color:=clBtnFace;
ResultView := NewListView( QRez, lvsDetail, [lvoGridLines], ImageList3, nil, nil ).SetAlign(caClient);//SetPosition(154, 34 ).SetSize( 248,246 );
    //Result.ListView1.LVBkColor := clBtnFace;
    ResultView.LVColAdd( 'Вариант ответа', taLeft, 120);
    ResultView.LVColAdd( 'Верно?', taLeft,60);
//QRez.WindowState := wsMaximized;
     k:=1;//!!!
   //Прочитать имя проекта
   fs.Read(ProjectName, sizeof(ProjectName));
  QRez.Caption:=ProjectName;

   try
    //Прочитать количество вопросов
    fs.Read(Count, sizeof(Count));

    //Запустить цикл чтения вопросов
    for i:=0 to Count-1 do
     begin
      //Создаю новую структуру в памяти для вопроса
      NewQuest:=New(PQuestion);
      //Читаю структуру
      fs.Read(NewQuest^, sizeof(TQuestion));
        //showmessage(int2str(k));
   NewQuest.Name:=(int2str(k)+GetText(NewQuest.Name)+';'+SL.Items[i]);//showmessage(NewQuest.Name);
      //Добавляю структуру в контейнер
      QuestionList.Add(NewQuest); k:=k+1;

      //Создаю новый элемент в дереве
 with QuestionTreeView^ do begin
 j:=TVInsert( 0, 0,NewQuest.Name);

 TVItemData[j]:=NewQuest;
  Font.FontStyle:=[fsunderline];
                           end;
     end;
   finally
    //Закрываю файл
    fs.Free;
  end;
  end;
end;
procedure  CloseCanclBttn(Dummy:pointer;Sender:PControl; var mouse:TMouseEventData);
begin
     toolbar1.TBButtonEnabled[0]:=True;
     toolbar1.TBButtonEnabled[1]:=True;
     toolbar1.TBButtonEnabled[4]:=True;
     toolbar1.TBButtonEnabled[6]:=True;
NewWizard.ModalResult := -1;
//NewWizard.Free;
//if NewWizard <> nil then QRez.Close;
//form.Show
//NewWizard.Close
end;

//NEW окнодля ввода названия и типа теста
procedure NewWizardClose(DummySelf,Sender: PControl;  var Accept: Boolean);
begin
 toolbar1.TBButtonEnabled[0]:=True;
 NewWizard.ModalResult := -1;
 NewWizard.Free;
// MsgOK('Закрытие Создание окна')
end;
Procedure NewWizardDestroy(DummySelf,Sender: PControl);
begin
// NewWizard.Free;
     toolbar1.TBButtonEnabled[0]:=True;
     toolbar1.TBButtonEnabled[1]:=True;
     toolbar1.TBButtonEnabled[4]:=True;
     toolbar1.TBButtonEnabled[6]:=True;
NewWizard.ModalResult := -1;
form.Show
 // Msgok('Destroy NewWizard Form')
end;
//Создание нового теста OnEnter !
procedure EditBox_Enter(DummySelf, Sender: PControl ; var Key: Char;
  Shift: DWORD);
begin
if key=#13 then
 begin
    if EditBox1.text= '' then exit;
   ProjectName:=EditBox1.Text; NewWizard.Hide;
QRezchildform(Sender);
NewWizard.ModalResult := -1;
 end;
end;

procedure New(Sender:pcontrol);
begin
 QuestionList.Clear;                                                                   //434
 NewWizard:=NewForm(Form,'Окно создания нового теста ').SetClientSize( 396,255  ).SetPosition( 367, 248 ).Tabulate;
 NewWizard.Color := TColor(clBtnface);
 NewWizard.Style := Form.Style and not (WS_MINIMIZEBOX or WS_MAXIMIZEBOX);//отключаем кнопку раскрыть и минимизировать
 NewWizard.Font.FontName := 'MS Sans Serif';
 NewWizard.Font.FontCharset := 0;
 NewWizard.Tag:=2;//HINT 0
 NewWizard.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));
 NewWizard.CanResize:=false;

 DaBttn :=NewButton( NewWizard, 'Да' ).SetPosition( 216, 224 ).SetSize( 75, 25 );
 DaBttn.OnClick:=TonEvent(MakeMethod(nil,@DaClickBttn));
 DaBttn.Tag:=3; //HINT
 DaBttn.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));
// DaBttn.OnKeyDown:=Tonkey(MakeMethod(nil,@Button1Entr));

 CanclBttn :=NewButton( NewWizard, 'Отмена' ).SetPosition( 304, 224 ).SetSize( 75, 25 );
 CanclBttn.OnClick:=TonEvent(MakeMethod(nil,@CloseCanclBttn));
 CanclBttn.Tag:=4; //HINT
 CanclBttn.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));

  Label1 := NewLabel( NewWizard, 'Редактор тестов' ).SetPosition( 156, 10 ).SetSize( 154, 0 );
  Label1.Font.Color := TColor($D67763);
  Label1.Color := TColor(clWhite);
  Label1.Font.FontHeight:=21;
  Label1.Font.FontWidth:=12;

  Label1 := NewLabel( NewWizard, 'Название теста' ).SetPosition( 156, 60 ).SetSize(108, 14 );
  Label1.Font.Color := TColor(clBlue);
  Label1.Color := TColor(clWhite);
  //поле для ввода названия теста
  EditBox1 := NewEditBox( NewWizard, [  ] ).SetPosition( 156, 78).SetSize( 182, 0);
  EditBox1.Color := clWindow;
  editbox1.Tag:=0;
  editbox1.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));
  editbox1.OnChar:=TOnChar(MakeMethod(nil,@EditBox_Enter));

    //Tooltip:='выбор типа теста';
Label5:= NewLabel( NewWizard, '' ).SetPosition( 144, 40).SetSize( 249,1 );
Label5.Color := TColor(clBtnShadow);
 PicStream := NewMemoryStream; //создаем поток для изображения
 // переводим данные из ресурса в поток
 Resource2Stream(PicStream,HInstance,'LOGOTIP',RT_RCDATA);
 //Указываем с какой позиции у нас будут читаться данные
 PicStream.Position := 0;
 gif := NewGif;
 gif.LoadFromStream(PicStream);

 PB := NewPaintBox(NewWizard);
 PB.OnPaint := TOnPaint( MakeMethod( nil, @DrawPaint ) );
 PB.Width :=  gif.Width ;
 PB.Height:=  gif.Height;
 PB.SetPosition(0,0);
 PB1 := NewPaintBox(NewWizard ).SetPosition(133, 0 ).SetSize(262, 216 );
 PB1.Color := TColor(clWhite);
 PB1.Tag:=2;
 PB1.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));  EditBox1.Focused:=true;
 HintWnd2:=CreateWindowEx(0,TOOLTIPS_CLASS,nil,0,CW_USEDEFAULT,CW_USEDEFAULT,CW_USEDEFAULT,CW_USEDEFAULT,NewWizard.GetWindowHandle,0,HInstance,nil);
 picstream.Free;
 NewWizard.OnClose:=TOnEventAccept(MakeMethod(nil,@NewWizardClose));
 NewWizard.ShowModal;
 NewWizard.OnDestroy:=TOnevent(MakeMethod(nil,@NewWizardDestroy));
 NewWizard.Free;
end;
//Open окно для открытия файла теста
procedure Open(Sender:pcontrol);
begin
   Dialog:=NewOpenSaveDialog('',FileFullPath('Project1.exe'),[]) ;
   Dialog.Filter := 'Файлы тестов|*.tst';
        Dialog.title := 'Открыть';
        Dialog.OpenDialog := true;
          if Dialog.Execute then begin
                       assign(f,Dialog.Filename);
                       LoadFile(Sender);
                                 end else
                                 begin
                                 //msgok('Отмена');
                                 toolbar1.TBButtonEnabled[0]:=True;
                                 exit;
                                 end;
//'All files|*.*|Text files*.txt;*.1st;*.diz'
end;
procedure OpenNew(Sender:pcontrol);
begin
   Dialog:=NewOpenSaveDialog('',FileFullPath('Project1.exe'),[]) ;
   Dialog.Filter := 'Файлы тестов|*.tst';
        Dialog.title := 'Открыть';
        Dialog.OpenDialog := true;
          if Dialog.Execute then begin
                       assign(f,Dialog.Filename);
                       LoadFileNew(Sender);
                                 end else begin
                                 DialogWasCanceled:=True;
                                 exit;
                                 end;
                                 
       // form.Focused:=true;
//'All files|*.*|Text files*.txt;*.1st;*.diz'
end;
procedure DaClickBttn_RedProjectName(Dummy:pointer;Sender:PControl; var mouse:TMouseEventData);
begin

 if (EditBox1.text='')then exit;
//if (ComboBox1.Items[ComboBox1.CurIndex ]<> 'Вопрос-варианты ответа')then exit;
ProjectName:=EditBox1.Text;
msgok('Dialog.Filename '+Dialog.Filename+#13#10+'ProjectName '+ProjectName);
//Dialog.Filename :=
QRez.Caption:=EditBox1.Text;
SaveFile(Sender);
NewWizard.Hide;
//QRezchildform(Sender);
NewWizard.ModalResult := -1;
end;
//RedProjectName окно редактирования имени теста
procedure RedProjectName(Sender:pcontrol);
begin
NewWizard:=NewForm(Form,'Окно редактирования имени теста').SetClientSize( 396,255  ).SetPosition( 367, 248 ).Tabulate;
 NewWizard.Color := TColor(clBtnface);
 NewWizard.Style := Form.Style and not (WS_MINIMIZEBOX or WS_MAXIMIZEBOX);//отключаем кнопку раскрыть и минимизировать
 NewWizard.Font.FontName := 'MS Sans Serif';
 NewWizard.Font.FontCharset := 0;
 NewWizard.Tag:=2;//HINT 0
 NewWizard.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));
 NewWizard.CanResize:=false;

 DaBttn :=NewButton( NewWizard, 'New' ).SetPosition( 216, 224 ).SetSize( 75, 25 );
 DaBttn.OnClick:=TonEvent(MakeMethod(nil,@DaClickBttn_RedProjectName)); //DaClickBttn
 DaBttn.Tag:=3; //HINT
 DaBttn.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));
// DaBttn.OnKeyDown:=Tonkey(MakeMethod(nil,@Button1Entr));

 CanclBttn :=NewButton( NewWizard, 'Отмена' ).SetPosition( 304, 224 ).SetSize( 75, 25 );
 CanclBttn.OnClick:=TonEvent(MakeMethod(nil,@CloseCanclBttn));
 CanclBttn.Tag:=4; //HINT
 CanclBttn.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));

  Label1 := NewLabel( NewWizard, 'Редактор тестов' ).SetPosition( 156, 10 ).SetSize( 154, 0 );
  Label1.Font.Color := TColor($D67763);
  Label1.Color := TColor(clWhite);
  Label1.Font.FontHeight:=21;
  Label1.Font.FontWidth:=12;

  Label1 := NewLabel( NewWizard, 'Название теста' ).SetPosition( 156, 60 ).SetSize(108, 14 );
  Label1.Font.Color := TColor(clBlue);
  Label1.Color := TColor(clWhite);

  //поле для ввода названия теста
  EditBox1 := NewEditBox( NewWizard, [  ] ).SetPosition( 156, 78).SetSize( 182, 0);
  EditBox1.Color := clWindow;
  //Записать имя проекта
  // ProjectName:=QRez.Caption;

  LoadFile2(Sender);

  EditBox1.Text:= ProjectName;
  editbox1.Tag:=0;
  editbox1.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));

    //Tooltip:='выбор типа теста';
Label5:= NewLabel( NewWizard, '' ).SetPosition( 144, 40).SetSize( 249,1 );
Label5.Color := TColor(clBtnShadow);
 PicStream := NewMemoryStream; //создаем поток для изображения
 // переводим данные из ресурса в поток
 Resource2Stream(PicStream,HInstance,'LOGOTIP',RT_RCDATA);
 //Указываем с какой позиции у нас будут читаться данные
 PicStream.Position := 0;
 gif := NewGif;
 gif.LoadFromStream(PicStream);

 PB := NewPaintBox(NewWizard);
 PB.OnPaint := TOnPaint( MakeMethod( nil, @DrawPaint ) );
 PB.Width :=  gif.Width ;
 PB.Height:=  gif.Height;
 PB.SetPosition(0,0);
 PB1 := NewPaintBox(NewWizard ).SetPosition(133, 0 ).SetSize(262, 216 );
 PB1.Color := TColor(clWhite);
 PB1.Tag:=2;
 PB1.OnMouseMove:=TonMouse(MakeMethod(nil,@mousemove));  EditBox1.Focused:=true;
 HintWnd2:=CreateWindowEx(0,TOOLTIPS_CLASS,nil,0,CW_USEDEFAULT,CW_USEDEFAULT,CW_USEDEFAULT,CW_USEDEFAULT,NewWizard.GetWindowHandle,0,HInstance,nil);
 picstream.Free;
 NewWizard.ShowModal;
// NewWizard.Free;
end;
function GenNum(const Num : KOLString ) : KOLString;
begin
result:=Copy(Num, 1, 2);
end;
function ReverseString(s: string): string;
var
  i: integer;
begin
  Result := '';
  if Trim(s) <> '' then
    for i := Length(s) downto 1 do
      Result := Result + s[i];
end;
procedure  Do_Some_new(Sender:pcontrol);
var
 OpenDD1:pOpenDirDialog;
  FindHandle : THandle;
  FindData : TWin32FindData;
  Files : PStrList;
        b: boolean;
        s: string;
  i:integer; //переменная цикла для имен файлов

  CurInx: integer;// Нужен для извлечения значений из списка файлов
  FolderStr: string; //Для имени папки ресурса картинок
begin
//Автоматическое назначение рисунков тесту
//Обработчик события Да
 SL:= NewStrList;// восстановленный список
                //для добавления картинок к вопросам
 Files:= NewStrList; //список файлов из папки

 OpenDD1 := NewOpenDirDialog( '', [  ] );

 //Set_Pic_Form.Add2AutoFree( OpenDD1 );
  if OpenDD1.Execute then begin
  Puth_Text.Text:=OpenDD1.Path+'\';

  FolderStr:=ReverseString(OpenDD1.Path);
  FolderStr:= ReverseString(Parse(FolderStr, #92));

  //***********************************************************
 //  Поиск списка файлов из данной пользователем папки
  // устанавливаем атрибуты файла
  FindData.dwFileAttributes := FILE_ATTRIBUTE_NORMAL;
  FindHandle := FindFirstFile(pAnsiChar(Puth_Text.Text+'\*.jpg'), FindData);
// если все Ok, тогда продолжаем
  if FindHandle <> INVALID_HANDLE_VALUE then
  begin
     b := true;
     while b do
     begin
       s := FindData.cFileName;
       // всякие точки и двоеточия нам не нужны 
       if (s<>'..') and (s<>'.') then
         Files.Add(s);
       b := FindNextFile(FindHandle, FindData);
     end;
  end;
  //msgok(Files.Text);
 // msgok(Files.Items[0]); //blank.jpg
//конец поиска файлов из папки ********************************

//Создаю список для добавления картинок
  CurInx:=0;// было CurInx:=1// Текущий индекс в списке Файлов что нашлись в папке
 for I := 1 to 20 do
 if str2int(CopyTail(ExtractFileNameWOext(Files.Items[CurInx]),2)) = i then begin
                                                        SL.Add(FolderStr+'/'+Files.Items[CurInx]);
                                                        if CurInx <= Files.Count-1 then inc(CurInx);

                                                                              end
                                                                              else
                                                                              //SL.Add('')
                                                                              SL.Add(FolderStr+'/'+'blank.jpg')

                          end
 (*конец  списка для добавления картинок*)
 else
 begin
 form.StatusText[0]:=pchar(' Выбор папки был отменен ');
 Exit;
 end;
 //msgok(SL.Items[19]);//нумерация с нуля!
 msgok( SL.Text);//нумерация с нуля!
 Files.free;
 OpenNew(Sender);
 if DialogWasCanceled then Exit;  //Если Диалог открытия был отменен, то выход
 Save(Sender);
 SL.free;
     toolbar1.TBButtonEnabled[0]:=True;
     toolbar1.TBButtonEnabled[1]:=True;
     toolbar1.TBButtonEnabled[2]:=True;
end;
procedure Close_Do_Some_new(DummySelf,Sender: PControl;  var Accept: Boolean);
begin
     toolbar1.TBButtonEnabled[0]:=True;
     toolbar1.TBButtonEnabled[1]:=True;
     toolbar1.TBButtonEnabled[2]:=True;
    // msgok('N');
     form.Show;
     //Applet.Focused:=true
end;
procedure Some_new(Sender:pcontrol);
var Set_Pic_Form:pcontrol;

    Panel_Puth_Text:pcontrol;

    Btn_OK_Puth_Text:pcontrol;


begin
//Автоматическое назначение рисунков тесту
 //Msgok('Some new');
 DialogWasCanceled:=False;
 Set_Pic_Form:=NewForm(Form,'Автоматическое назначение рисунков тесту').SetclientSize( 350, 36 ).Tabulate;
 Set_Pic_Form.CenterOnParent;
 Set_Pic_Form.Color := TColor(clBtnface);
 Set_Pic_Form.Style := Form.Style and not (WS_MINIMIZEBOX or WS_MAXIMIZEBOX);//отключаем кнопку раскрыть и минимизировать
 //Set_Pic_Form.StayOnTop:= True;
 Set_Pic_Form.Font.FontName := 'MS Sans Serif';
 Set_Pic_Form.Font.FontCharset := 0;
 Set_Pic_Form.OnClose:=TOnEventAccept(MakeMethod(nil,@Close_Do_Some_new));


 Panel_Puth_Text := NewPanel( Set_Pic_Form , esRaised ).placeunder.SetSize( 0, 30 ).SetAlign (caBottom );
Puth_Text := NewEditBox( Panel_Puth_Text, [  ] ).SetAlign ( caClient );
Puth_Text.Text := 'Путь к папке';
Puth_Text.Color := TColor(clWindow);
Btn_OK_Puth_Text := NewButton( Panel_Puth_Text, 'Доб картинки' ).SetAlign ( caRight ).SetSize( 120, 0 );
Btn_OK_Puth_Text.OnClick:=TonEvent(MakeMethod(nil,@Do_Some_new));
end;
Procedure MakeNumericList;
var i,j:integer;
begin
 if SLNum = nil then SLNum:= NewStrList// создадим пустой список нумерации
 else Exit;
 // s:='';//пустая строка
 //Заполняем
 SLNum.Add('00');//Превое значение записывается в ячейку 0 мне нужно с 1
 //поэтому делаем не хитрый маневр
 for i := 1 to 40 do
  for j := 1 to 20 do begin
    if j in [1..9] then
    SLNum.Add(int2str(i)+'0'+int2str(j))
     else
    SLNum.Add(int2str(i)+int2str(j))
                        end;
 // Msgok('SLNum.Count '+int2str(SLNum.Count))//SLNum.Text
end;
procedure RadioNumClick(Dummy: Pointer;Sender:pControl);
begin  //Общий сброс
  BooleanDefNum:= False;
  BooleanAltNum := False;
  BooleanNoNum := False;
  BooleanASIs:=False;

 case sender.Tag of //Выбор одного из
   1: BooleanDefNum := True;
   2: BooleanAltNum := True;
   3: BooleanNoNum := True;
   4: BooleanASIs := True;
 end;{End of case}
end;

procedure ExOptions(Sender:pcontrol);
begin
ExOption:=NewForm(Form,'Режим нумерации вопросов').SetclientSize( 350,130 ).Tabulate;
with ExOption^ do begin
 CenterOnParent;
 Color := TColor(clBtnface);
 Style := Form.Style and not (WS_MINIMIZEBOX or WS_MAXIMIZEBOX);//отключаем кнопку раскрыть и минимизировать
 //Set_Pic_Form.StayOnTop:= True;
 Font.FontName := 'MS Sans Serif';
 Font.FontCharset := 0;
 GroupBox:= NewGroupBox(ExOption, ' Выбор режима ' ).setalign( caClient ); //autosize(true) .CenterOnParent

 RadioDefNum := NewRadioBox(GroupBox, 'По умолчанию 123' ).PlaceDown.AutoSize(true);
 RadioDefNum.Tag:=1;

 //BooleanDefNum:= TRUE;

 //BooleanAltNum:= False;
 RadioAltNum:= NewRadioBox(GroupBox, 'Альтернативная 101,102,...,4020' ).PlaceDown.AutoSize(true);
 RadioAltNum.Tag:=2;

 RadioNoNum:= NewRadioBox(GroupBox, 'Без нумерации' ).PlaceDown.AutoSize(true);
 RadioNoNum.Tag:=3;

 RadioAsIs:= NewRadioBox(GroupBox, 'Сохраненная в данном тесте' ).PlaceDown.AutoSize(true);
 RadioAsIs.Tag:=4;

 //Подключаем события по нажатию радио кнопок Def и Alt
 RadioDefNum.OnClick := TOnEvent(MakeMethod(nil, @RadioNumClick));
 RadioAltNum.OnClick := TOnEvent(MakeMethod(nil, @RadioNumClick));
 RadioNoNum.OnClick := TOnEvent(MakeMethod(nil, @RadioNumClick));
 RadioAsIs.OnClick := TOnEvent(MakeMethod(nil, @RadioNumClick));

 if BooleanDefNum then  //По умолчанию 123
                    Begin
 RadioDefNum.GetWindowHandle;
 RadioDefNum.SetRadioChecked
                      end;
 if BooleanAltNum then //Альтернативная 101,102,...,4020
                    Begin
 RadioAltNum.GetWindowHandle;
 RadioAltNum.SetRadioChecked
                    end;
 if BooleanNoNum then //Без нумерации
                    Begin
 RadioNoNum.GetWindowHandle;
 RadioNoNum.SetRadioChecked
                    end;
 if BooleanAsIs then //Сохраненная в данном тесте
                    Begin
 RadioAsIs.GetWindowHandle;
 RadioAsIs.SetRadioChecked
                    end;

        end; //End of ExOption
end;
procedure DoWorkToolBar(Sender:pcontrol);
 begin
    case toolbar1.CurIndex of
     0:{NEW}Begin
     k:=1;
     toolbar1.TBButtonEnabled[0]:=False;
     toolbar1.TBButtonEnabled[1]:=False;
     toolbar1.TBButtonEnabled[4]:=False;
     toolbar1.TBButtonEnabled[6]:=False;
     New(Sender);
            end;
     1:{Open}Begin
            toolbar1.TBButtonEnabled[0]:=False;
            toolbar1.TBButtonEnabled[4]:=True;
            Open(Sender);
              end;
     2:{Print};
     4:{'Options'}
     RedProjectName(Sender); //showmessage('Options')
     6:begin {Add Pic}
     //showmessage('Help')
     toolbar1.TBButtonEnabled[0]:=False;
     toolbar1.TBButtonEnabled[1]:=False;
     toolbar1.TBButtonEnabled[2]:=False;
       Some_new(Sender);
     end;
     7:begin {'ExOptions'}
         ExOptions(Sender)
        end;
     9:Applet.Close;{Exit}
 end;{case}
end;
procedure doWorkMenu(Dummy:pointer;Sender:pcontrol;Item:Integer);
   //обработка  пунктов меню
   begin
    case Item of
     1:{NEW} begin
     k:=1;
     toolbar1.TBButtonEnabled[0]:=False;
     toolbar1.TBButtonEnabled[1]:=False;
     toolbar1.TBButtonEnabled[4]:=False;
     toolbar1.TBButtonEnabled[6]:=False;
     New(Sender);
              end;
     2:{Open}Open(Sender);
     4:begin {Print}
     msgok('Print')
       end;
     6:Applet.Close;{Exit}
     8:begin {Options}
     msgok('Options')
       end;
    10:begin {how to play}
     msgok('how to play')
       end;
    11:;{O program}//Oprog(Sender);
    end;{case}
   end;
Begin
k:=1;//!!!
Applet := NewApplet('Редактор тестов');
//Applet.Visible:= False;
form:=NewForm(Applet,'Редактор тестов').SetClientSize( 547, 359  ).CenterOnParent;
//Applet := form;
Form.Color := TColor(clBtnShadow);
//form.Tag:=5;
//Form.WindowState := wsMaximized;
Menu := NewMenu( form, 0, [ 'Файл', '('
      , 'Создать', 'Открыть', '-' + '', 'Печать',
       '-' + '', 'Выход', ')', 'Сервис'
      , '(', 'Настройка программы', ')', 'Помощь', '('
      , 'Как пользоваться', 'О программе', ')', '' ],TOnMenuItem( MakeMethod( nil, @doWorkMenu )) );
 {$R Form1_Toolbar1.res}
Toolbar1 := NewToolbar( Form, caTop, [tboFlat],0, [ '', '', '', '-', '', '-', '', '', '-', '' ], [ 0, 1, 2, -2, 3, -2, 4, 5, -2, 6 ] ).SetAlign ( caTop );
Toolbar1.TBBtnImgWidth := 17;
Toolbar1.TBAddBitmap( LoadMappedBitmapEx( Toolbar1, hInstance, 'FORM1_TBBMP5000', [ clFuchsia, Color2RGB( clBtnFace ) ] ) );
ToolbarSetTooltips( Toolbar1,Toolbar1.TBIndex2Item( 0 ), [ 'Новый', 'Открыть', 'Печатать', '', 'редак-ть','','Справка','О программе', '', 'Выход' ] );
//Toolbar1.TBSetTooltips( Toolbar1.TBIndex2Item( 0 ), [ 'открыть', 'закрыть', 'сохранить', 'печатать', '','спать','', 'вставать', 'кровать','', 'знать' ] );
form.StatusText[0]:=pchar('');
  //область для работы
{меню файл}
    {$R Form1_N4_BMP.res}
Menu.ItemBitmap[ 1 ]:=LoadBmp( hInstance, 'FORM1_N4_BMP_BITMAP', Menu );
    {$R Form1_N5_BMP.res}
Menu.ItemBitmap[ 2 ]:=LoadBmp( hInstance, 'FORM1_N5_BMP_BITMAP', Menu );
    {$R Form1_N9_BMP.res}
Menu.ItemBitmap[ 4 ]:=LoadBmp( hInstance, 'FORM1_N9_BMP_BITMAP', Menu );
    {$R Form1_N11_BMP.res}
Menu.ItemBitmap[ 6 ]:=LoadBmp( hInstance, 'FORM1_N11_BMP_BITMAP', Menu );
{меню редактир}
    {$R Form1_N12_BMP.res}
Menu.ItemBitmap[ 8 ]:=LoadBmp( hInstance, 'FORM1_N12_BMP_BITMAP', Menu );
{меню хелп}
    {$R Form1_N13_BMP.res}
Menu.ItemBitmap[ 10 ]:=LoadBmp( hInstance, 'FORM1_N13_BMP_BITMAP', Menu );
    {$R Form1_N14_BMP.res}
Menu.ItemBitmap[ 11 ]:=LoadBmp( hInstance, 'FORM1_N14_BMP_BITMAP', Menu );

{$R Form1_Toolbar2.res}
{$R Form1_ToolbarExst.res}
Toolbar1.OnTBClick:=TonEvent(MakeMethod(nil,@DoWorkToolBar));
Applet.OnMessage:=TOnMessage(MakeMethod(nil,@AB00));
Applet.OnShow:=TOnevent(MakeMethod(nil,@FormShow));
Applet.OnDestroy:=TOnevent(MakeMethod(nil,@FormDestroy));
HintWnd:=CreateWindowEx(0,TOOLTIPS_CLASS,nil,0,CW_USEDEFAULT,CW_USEDEFAULT,CW_USEDEFAULT,CW_USEDEFAULT,form.GetWindowHandle,0,HInstance,nil);
//form.OnMouseLeave:=TonEvent(MakeMethod(nil,@MouseLeave));
IsSaved:=false;
IsSaved2:=false;
toolbar1.TBButtonEnabled[4]:=False;
DialogWasCanceled:=False;//Флаг не было отмены
MakeNumericList;//Заполняем для альтернативной нумерации
BooleanDefNum:= TRUE;//по умолчанию включена 123...
BooleanAltNum:= False;//по умолчанию выключена 101 102...
BooleanNoNum:=  False;//по умолчанию выключена Нет нумерации
DataWasFixed:=  False; (* Флаг о фиксации данных\ по умолчанию False *)
 {$R OneTool.res}
//for OneTool
Run(Applet);//Form
//ReportMemoryLeaksOnShutdown := True;
end.
