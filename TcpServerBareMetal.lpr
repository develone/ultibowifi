program TcpServerBareMetal;

{$mode objfpc}{$H+}

{ Raspberry Pi 2 Application                                                   }
{  Add your program code below, add additional units to the "uses" section if  }
{  required and create new units by selecting File, New Unit from the menu.    }
{                                                                              }
{  To compile your program select Run, Compile (or Run, Build) from the menu.  }
{                                                                              }
{  To build for the QEMU target select Project, Project Options ... from the   }
{  menu, go to Config and Target and choose the appropriate Target Controller. }

uses
  RaspberryPi2,
 GlobalConfig,
  GlobalConst,
  GlobalTypes,
 Platform,
  Threads,

 Console,
 HTTP,         {Include HTTP and WebStatus so we can see from a web browser what is happening}
 WebStatus,
 SysUtils,  { TimeToStr & Time }
 Classes,
 { needed to use ultibo-tftp  }
 uTFTP,
 Winsock2,
 { needed to use ultibo-tftp  }
 { needed for telnet }
      Shell,
     ShellFilesystem,
     ShellUpdate,
     RemoteShell,
  { needed for telnet }
 Logging,
 Syscalls,
 FileSystem,  {Include the file system core and interfaces}
 FATFS,       {Include the FAT file system driver}
 MMC;         {Include the MMC/SD core to access our SD card}

const
  SERVER_PORT = 5000;

var
  ListenSocket, ClientSocket: TSocket;
  ServerAddr: TSockAddrIn;
  Buffer: array[0..255] of AnsiChar;
  BytesRead: Integer;
 Handle:THandle;
 Handle1:THandle;
 HTTPListener:THTTPListener;
 IPAddress : string;
 Filename:String;
 SearchRec:TSearchRec;
 {Classes required}
 StringList:TStringList;
 FileStream:TFileStream;

function WaitForIPComplete : string;
var

  TCP : TWinsock2TCPClient;

begin

  TCP := TWinsock2TCPClient.Create;

  Result := TCP.LocalAddress;

  if (Result = '') or (Result = '0.0.0.0') or (Result = '255.255.255.255') then

    begin

      while (Result = '') or (Result = '0.0.0.0') or (Result = '255.255.255.255') do

        begin

          sleep (1500);

          Result := TCP.LocalAddress;

        end;

    end;

  TCP.Free;

end;
procedure Msg (Sender : TObject; s : string); 
begin
  ConsoleWindowWriteLn (Handle1, s);
end;

procedure WaitForSDDrive;
begin
  while not DirectoryExists ('C:\') do sleep (500);
end;

 begin
 // wait for IP address and SD Card to be initialised.
 WaitForSDDrive;
 IPAddress := WaitForIPComplete;
 {Create and start the HTTP Listener for our web status page}
 HTTPListener:=THTTPListener.Create;
 HTTPListener.Active:=True;
 {Wait a few seconds for all initialization (like filesystem and network) to be done}
 Sleep(5000);
 {Register the web status page, the "Thread List" page will allow us to see what is happening in the example}
 WebStatusRegister(HTTPListener,'','',True);
   Handle:=ConsoleWindowCreate(ConsoleDeviceGetDefault,CONSOLE_POSITION_TOPLEFT,True);
   ConsoleWindowWriteLn(Handle, 'writing top left handle');
   Handle1:=ConsoleWindowCreate(ConsoleDeviceGetDefault,CONSOLE_POSITION_TOPRIGHT,True);
   ConsoleWindowWriteLn(Handle1, 'writing top right handle1');
   ConsoleWindowWriteLn (Handle1, 'Local Address ' + IPAddress);
   SetOnMsg (@Msg);
   ConsoleWindowWriteLn(Handle, TimeToStr(Time));

    ListenSocket := socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);
  if ListenSocket = INVALID_SOCKET then
    Exit;

  FillChar(ServerAddr, SizeOf(ServerAddr), 0);
  ServerAddr.sin_family := AF_INET;
  ServerAddr.sin_addr.s_addr := htonl(INADDR_ANY);
  ServerAddr.sin_port := htons(SERVER_PORT);

  if bind(ListenSocket, @ServerAddr, SizeOf(ServerAddr)) = SOCKET_ERROR then
  begin
    closesocket(ListenSocket);
    Exit;
  end;

  if listen(ListenSocket, SOMAXCONN) = SOCKET_ERROR then
  begin
    closesocket(ListenSocket);
    Exit;
  end;

  while True do
  begin
    ClientSocket := accept(ListenSocket, nil, nil);
    if ClientSocket <> INVALID_SOCKET then
    begin
      BytesRead := recv(ClientSocket, Buffer[0], SizeOf(Buffer) - 1, 0);
      if BytesRead > 0 then
      begin
        Buffer[BytesRead] := #0;
        send(ClientSocket, Buffer[0], BytesRead, 0);
      end;
      closesocket(ClientSocket);
    end;
  end;
end.
