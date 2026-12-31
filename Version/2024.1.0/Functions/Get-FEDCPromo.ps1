<#
.SYNOPSIS
.DESCRIPTION
.LINK
.NOTES

 //==================================================================================================\\ 
//  Module     : [FightingEntropy()][2024.1.0]                                                        \\
\\  Date       : 2026-12-31 11:20:48                                                                  //
 \\==================================================================================================// 

    FileName   : Get-FEDCPromo.ps1
    Solution   : [FightingEntropy()][2024.1.0]
    Purpose    : For the promotion of a FightingEntropy (ADDS/Various) Domain Controller
    Author     : Michael C. Cook Sr.
    Contact    : @mcc85s
    Primary    : @mcc85s
    Created    : 2023-04-05
    Modified   : 2024-01-21
    Demo       : N/A
    Version    : 0.0.0 - () - Finalized functional version 1
    TODO       : [~] Implement the multiple functions (FEDCPromo/FEDCFound/FEADLogin)
                     all merged into one user interface through GUI update 1/18/2023

.Example
#>

Function Get-FEDCPromo
{
    [CmdLetBinding()]Param(
    [Parameter()][UInt32]$Mode=0,
    [Parameter()][String]$InputPath)

    # Check for server operating system
    If (Get-CimInstance Win32_OperatingSystem | ? Caption -notmatch Server)
    {
        Throw "Must use Windows Server operating system"
    }

    # // =======================================================================
    # // | [Xaml.Property]: Allows each Xaml control to be indexed, uniquely   |
    # // | named, filterable by type, and its control may be directly accessed |
    # // =======================================================================
    Class XamlProperty
    {
        [UInt32]       $Index
        [String] $DisplayName
        [String]        $Name
        [Object]        $Type
        [Object]     $Control
        XamlProperty([UInt32]$Index,[String]$Name,[Object]$Object)
        {
            $This.Index   = $Index
            $This.Name    = $Name
            $This.Type    = $Object.GetType().Name
            $This.Control = $Object
        }
        SetDisplayName([String]$DisplayName)
        {
            $This.DisplayName = $DisplayName
        }
        [String] ToString()
        {
            Return $This.Name
        }
    }

    # // ============================================================================
    # // | [Xaml.Window]: Provides an object for a chunk of Xaml to be instantiated |
    # // ============================================================================

    Class XamlWindow
    {
        Hidden [Object]        $Xaml
        Hidden [Object]         $Xml
        [String[]]            $Names
        [Object]              $Types
        [Object]               $Node
        [Object]                 $IO
        [Object]          $Exception
        XamlWindow([String]$Xaml)
        {           
            If (!$Xaml)
            {
                Throw "Invalid XAML Input"
            }

            [System.Reflection.Assembly]::LoadWithPartialName('presentationframework')

            $This.Xaml               = $Xaml
            $This.Xml                = [XML]$Xaml
            $This.Names              = $This.FindNames()
            $This.Types              = @( )
            $This.Node               = [System.Xml.XmlNodeReader]::New($This.Xml)
            $This.IO                 = [System.Windows.Markup.XamlReader]::Load($This.Node)
            
            ForEach ($X in 0..($This.Names.Count-1))
            {
                $Name                = $This.Names[$X]
                $Object              = $This.IO.FindName($Name)
                $This.IO             | Add-Member -MemberType NoteProperty -Name $Name -Value $Object -Force
                If (!!$Object)
                {
                    $This.Types     += $This.XamlProperty($This.Types.Count,$Name,$Object)
                }
            }
        }
        [String[]] FindNames()
        {
            Return [Regex]::Matches($This.Xaml,"( Name\=\`"\w+`")").Value -Replace "( Name=|`")",""
        }
        [Object] XamlProperty([UInt32]$Index,[String]$Name,[Object]$Object)
        {
            Return [XamlProperty]::New($Index,$Name,$Object)
        }
        [Object] Get([String]$Name)
        {
            $Item = $This.Types | ? Name -eq $Name
            If ($Item)
            {
                Return $Item.Control
            }
            Else
            {
                Return $Null
            }
        }
        Invoke()
        {
            Try
            {
                $This.IO.Dispatcher.InvokeAsync({ $This.IO.ShowDialog() }).Wait()
            }
            Catch
            {
                $This.Exception = $PSItem
            }
        }
        [String] ToString()
        {
            Return "<FightingEntropy.XamlWindow>"
        }
    }

    # // =====================================================
    # // | [Xaml.FEDCPromo]: Xaml for the utiilty, FEDCPromo |
    # // =====================================================

    Class FEDCPromoXaml
    {
        Static [String] $Content = @(
        '<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"',
        '        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"',
        '        Title="[FightingEntropy(π)]://Domain Controller Provisioning"',
        '        Width="550"',
        '        Height="480"',
        '        Topmost="True"',
        '        ResizeMode="NoResize"',
        '        Icon="C:\ProgramData\Secure Digits Plus LLC\FightingEntropy\2024.1.0\Graphics\icon.ico"',
        '        HorizontalAlignment="Center"',
        '        WindowStartupLocation="CenterScreen"',
        '        FontFamily="Consolas"',
        '        Background="#5F5F50">',
        '    <Window.Resources>',
        '        <Style x:Key="DropShadow">',
        '            <Setter Property="TextBlock.Effect">',
        '                <Setter.Value>',
        '                    <DropShadowEffect ShadowDepth="1"/>',
        '                </Setter.Value>',
        '            </Setter>',
        '        </Style>',
        '        <Style TargetType="{x:Type TextBox}" BasedOn="{StaticResource DropShadow}">',
        '            <Setter Property="TextBlock.TextAlignment" Value="Left"/>',
        '            <Setter Property="VerticalContentAlignment" Value="Center"/>',
        '            <Setter Property="HorizontalContentAlignment" Value="Left"/>',
        '            <Setter Property="Height" Value="24"/>',
        '            <Setter Property="Margin" Value="4"/>',
        '            <Setter Property="FontSize" Value="12"/>',
        '            <Setter Property="Foreground" Value="#000000"/>',
        '            <Setter Property="TextWrapping" Value="Wrap"/>',
        '            <Style.Resources>',
        '                <Style TargetType="Border">',
        '                    <Setter Property="CornerRadius" Value="2"/>',
        '                </Style>',
        '            </Style.Resources>',
        '        </Style>',
        '        <Style TargetType="{x:Type PasswordBox}" BasedOn="{StaticResource DropShadow}">',
        '            <Setter Property="TextBlock.TextAlignment" Value="Left"/>',
        '            <Setter Property="VerticalContentAlignment" Value="Center"/>',
        '            <Setter Property="HorizontalContentAlignment" Value="Left"/>',
        '            <Setter Property="Margin" Value="4"/>',
        '            <Setter Property="Height" Value="24"/>',
        '        </Style>',
        '        <Style TargetType="CheckBox">',
        '            <Setter Property="VerticalAlignment" Value="Center"/>',
        '            <Setter Property="HorizontalAlignment" Value="Center"/>',
        '            <Setter Property="VerticalContentAlignment" Value="Center"/>',
        '            <Setter Property="HorizontalContentAlignment" Value="Center"/>',
        '            <Setter Property="Height" Value="24"/>',
        '            <Setter Property="Margin" Value="5"/>',
        '        </Style>',
        '        <Style x:Key="CheckBox_DG" TargetType="CheckBox" BasedOn="{StaticResource {x:Type CheckBox}}">',
        '            <Setter Property="Height" Value="Auto"/>',
        '            <Setter Property="Margin" Value="0"/>',
        '        </Style>',
        '        <Style TargetType="ToolTip">',
        '            <Setter Property="Background" Value="#000000"/>',
        '            <Setter Property="Foreground" Value="#66D066"/>',
        '        </Style>',
        '        <Style TargetType="TabItem">',
        '            <Setter Property="FontWeight" Value="Bold"/>',
        '            <Setter Property="Template">',
        '                <Setter.Value>',
        '                    <ControlTemplate TargetType="TabItem">',
        '                        <Border Name="Border"',
        '                                BorderThickness="2"',
        '                                BorderBrush="Black"',
        '                                CornerRadius="5"',
        '                                Margin="1">',
        '                            <ContentPresenter x:Name="ContentSite"',
        '                                              VerticalAlignment="Center"',
        '                                              HorizontalAlignment="Right"',
        '                                              ContentSource="Header"',
        '                                              Margin="5"/>',
        '                        </Border>',
        '                        <ControlTemplate.Triggers>',
        '                            <Trigger Property="IsSelected" Value="True">',
        '                                <Setter TargetName="Border"',
        '                                        Property="Background"',
        '                                        Value="#4444FF"/>',
        '                                <Setter Property="Foreground"',
        '                                        Value="#FFFFFF"/>',
        '                            </Trigger>',
        '                            <Trigger Property="IsSelected" Value="False">',
        '                                <Setter TargetName="Border"',
        '                                        Property="Background"',
        '                                        Value="#DFFFBA"/>',
        '                                <Setter Property="Foreground"',
        '                                        Value="#000000"/>',
        '                            </Trigger>',
        '                            <Trigger Property="IsEnabled" Value="False">',
        '                                <Setter TargetName="Border"',
        '                                        Property="Background"',
        '                                        Value="#6F6F6F"/>',
        '                                <Setter Property="Foreground"',
        '                                        Value="#9F9F9F"/>',
        '                            </Trigger>',
        '                        </ControlTemplate.Triggers>',
        '                    </ControlTemplate>',
        '                </Setter.Value>',
        '            </Setter>',
        '        </Style>',
        '        <Style TargetType="Button">',
        '            <Setter Property="Margin" Value="5"/>',
        '            <Setter Property="Padding" Value="5"/>',
        '            <Setter Property="Height" Value="30"/>',
        '            <Setter Property="FontWeight" Value="Light"/>',
        '            <Setter Property="FontSize" Value="12"/>',
        '            <Setter Property="Foreground" Value="Black"/>',
        '            <Setter Property="Background" Value="#DFFFBA"/>',
        '            <Setter Property="BorderThickness" Value="2"/>',
        '            <Setter Property="VerticalContentAlignment" Value="Center"/>',
        '            <Style.Resources>',
        '                <Style TargetType="Border">',
        '                    <Setter Property="CornerRadius" Value="5"/>',
        '                </Style>',
        '            </Style.Resources>',
        '        </Style>',
        '        <Style TargetType="ComboBox">',
        '            <Setter Property="Height" Value="24"/>',
        '            <Setter Property="Margin" Value="5"/>',
        '            <Setter Property="FontSize" Value="12"/>',
        '            <Setter Property="FontWeight" Value="Normal"/>',
        '        </Style>',
        '        <Style TargetType="TabControl">',
        '            <Setter Property="TabStripPlacement" Value="Top"/>',
        '            <Setter Property="HorizontalContentAlignment" Value="Center"/>',
        '            <Setter Property="Background" Value="LightYellow"/>',
        '        </Style>',
        '        <Style TargetType="GroupBox">',
        '            <Setter Property="Margin" Value="5"/>',
        '            <Setter Property="Padding" Value="5"/>',
        '            <Setter Property="BorderThickness" Value="2"/>',
        '            <Setter Property="BorderBrush" Value="Black"/>',
        '            <Setter Property="Foreground" Value="Black"/>',
        '        </Style>',
        '        <Style TargetType="TextBox" x:Key="Block">',
        '            <Setter Property="Margin" Value="5"/>',
        '            <Setter Property="Padding" Value="5"/>',
        '            <Setter Property="FontFamily" Value="Consolas"/>',
        '            <Setter Property="Height" Value="180"/>',
        '            <Setter Property="FontSize" Value="10"/>',
        '            <Setter Property="FontWeight" Value="Normal"/>',
        '            <Setter Property="AcceptsReturn" Value="True"/>',
        '            <Setter Property="VerticalAlignment" Value="Top"/>',
        '            <Setter Property="TextAlignment" Value="Left"/>',
        '            <Setter Property="VerticalContentAlignment" Value="Top"/>',
        '            <Setter Property="VerticalScrollBarVisibility" Value="Visible"/>',
        '            <Setter Property="TextBlock.Effect">',
        '                <Setter.Value>',
        '                    <DropShadowEffect ShadowDepth="1"/>',
        '                </Setter.Value>',
        '            </Setter>',
        '        </Style>',
        '        <Style TargetType="DataGrid">',
        '            <Setter Property="Margin" Value="5"/>',
        '            <Setter Property="AutoGenerateColumns" Value="False"/>',
        '            <Setter Property="AlternationCount" Value="3"/>',
        '            <Setter Property="HeadersVisibility" Value="Column"/>',
        '            <Setter Property="CanUserResizeRows" Value="False"/>',
        '            <Setter Property="CanUserAddRows" Value="False"/>',
        '            <Setter Property="IsReadOnly" Value="True"/>',
        '            <Setter Property="IsTabStop" Value="True"/>',
        '            <Setter Property="IsTextSearchEnabled" Value="True"/>',
        '            <Setter Property="SelectionMode" Value="Extended"/>',
        '            <Setter Property="ScrollViewer.CanContentScroll" Value="True"/>',
        '            <Setter Property="ScrollViewer.VerticalScrollBarVisibility" Value="Auto"/>',
        '            <Setter Property="ScrollViewer.HorizontalScrollBarVisibility" Value="Auto"/>',
        '        </Style>',
        '        <Style TargetType="DataGridRow">',
        '            <Setter Property="BorderBrush" Value="Black"/>',
        '        </Style>',
        '        <Style TargetType="DataGridColumnHeader">',
        '            <Setter Property="FontSize"   Value="8"/>',
        '            <Setter Property="FontWeight" Value="Medium"/>',
        '            <Setter Property="Margin" Value="2"/>',
        '            <Setter Property="Padding" Value="2"/>',
        '        </Style>',
        '        <Style TargetType="Label">',
        '            <Setter Property="Margin" Value="5"/>',
        '            <Setter Property="FontWeight" Value="Light"/>',
        '            <Setter Property="Background" Value="Black"/>',
        '            <Setter Property="Foreground" Value="White"/>',
        '            <Setter Property="BorderBrush" Value="Gray"/>',
        '            <Setter Property="BorderThickness" Value="2"/>',
        '            <Setter Property="HorizontalContentAlignment" Value="Center"/>',
        '            <Style.Resources>',
        '                <Style TargetType="Border">',
        '                    <Setter Property="CornerRadius" Value="5"/>',
        '                </Style>',
        '            </Style.Resources>',
        '        </Style>',
        '        <Style x:Key="Label_L" TargetType="Label" BasedOn="{StaticResource {x:Type Label}}">',
        '            <Setter Property="HorizontalContentAlignment" Value="Left"/>',
        '        </Style>',
        '        <Style x:Key="Label_R" TargetType="Label" BasedOn="{StaticResource {x:Type Label}}">',
        '            <Setter Property="HorizontalContentAlignment" Value="Right"/>',
        '        </Style>',
        '        <Style x:Key="Label_B" TargetType="Label" BasedOn="{StaticResource {x:Type Label}}">',
        '            <Setter Property="FontWeight" Value="Bold"/>',
        '            <Setter Property="BorderBrush" Value="Black"/>',
        '        </Style>',
        '        <Style x:Key="LabelGray" TargetType="Label" BasedOn="{StaticResource Label_B}">',
        '            <Setter Property="Background" Value="DarkSlateGray"/>',
        '            <Setter Property="Foreground" Value="White"/>',
        '        </Style>',
        '        <Style x:Key="LabelRed" TargetType="Label" BasedOn="{StaticResource Label_B}">',
        '            <Setter Property="Background" Value="IndianRed"/>',
        '            <Setter Property="Foreground" Value="White"/>',
        '        </Style>',
        '        <Style x:Key="Line" TargetType="Border">',
        '            <Setter Property="Background" Value="Black"/>',
        '            <Setter Property="BorderThickness" Value="0"/>',
        '            <Setter Property="Margin" Value="4"/>',
        '        </Style>',
        '    </Window.Resources>',
        '    <Grid Margin="5">',
        '        <Grid.Resources>',
        '            <Style TargetType="Grid">',
        '                <Setter Property="Background" Value="LightYellow"/>',
        '            </Style>',
        '        </Grid.Resources>',
        '        <Grid.RowDefinitions>',
        '            <RowDefinition Height="40"/>',
        '            <RowDefinition Height="*"/>',
        '            <RowDefinition Height="40"/>',
        '        </Grid.RowDefinitions>',
        '        <Grid Grid.Row="0">',
        '            <Grid.ColumnDefinitions>',
        '                <ColumnDefinition Width="80"/>',
        '                <ColumnDefinition Width="80"/>',
        '                <ColumnDefinition Width="*"/>',
        '            </Grid.ColumnDefinitions>',
        '            <Label Grid.Column="0"',
        '                   Content="Command"',
        '                   HorizontalContentAlignment="Center"/>',
        '            <ComboBox Grid.Column="1" Name="CommandSlot">',
        '                <ComboBoxItem Content="Forest"/>',
        '                <ComboBoxItem Content="Tree"/>',
        '                <ComboBoxItem Content="Child"/>',
        '                <ComboBoxItem Content="Clone"/>',
        '            </ComboBox>',
        '            <DataGrid Grid.Column="2"',
        '                      Margin="10"',
        '                      Name="Command"',
        '                      HeadersVisibility="None">',
        '                <DataGrid.Columns>',
        '                    <DataGridTextColumn Header="Description"',
        '                                        Width="*"',
        '                                        Binding="{Binding Description}"/>',
        '                </DataGrid.Columns>',
        '            </DataGrid>',
        '        </Grid>',
        '        <TabControl Grid.Row="1"',
        '                    Name="Main">',
        '            <TabItem Header="System"',
        '                     Name="SystemTab">',
        '                <Grid>',
        '                    <Grid.RowDefinitions>',
        '                        <RowDefinition Height="30"/>',
        '                        <RowDefinition Height="45"/>',
        '                        <RowDefinition Height="40"/>',
        '                        <RowDefinition Height="*"/>',
        '                        <RowDefinition Height="40"/>',
        '                        <RowDefinition Height="40"/>',
        '                        <RowDefinition Height="40"/>',
        '                    </Grid.RowDefinitions>',
        '                    <DataGrid Grid.Row="0"',
        '                              Name="SystemCaption"',
        '                              HeadersVisibility="None">',
        '                        <DataGrid.Columns>',
        '                            <DataGridTextColumn Header="Caption"',
        '                                                Width="*"',
        '                                                Binding="{Binding Caption}"/>',
        '                        </DataGrid.Columns>',
        '                    </DataGrid>',
        '                    <DataGrid Grid.Row="1"',
        '                              Name="SystemExtension">',
        '                        <DataGrid.Columns>',
        '                            <DataGridTextColumn Header="Version"',
        '                                                Width="80"',
        '                                                Binding="{Binding Version}"/>',
        '                            <DataGridTextColumn Header="Build"',
        '                                                Width="50"',
        '                                                Binding="{Binding Build}"/>',
        '                            <DataGridTextColumn Header="Serial"',
        '                                                Width="*"',
        '                                                Binding="{Binding Serial}"/>',
        '                            <DataGridTextColumn Header="Language"',
        '                                                Width="50"',
        '                                                Binding="{Binding Language}"/>',
        '                            <DataGridTextColumn Header="Product"',
        '                                                Width="50"',
        '                                                Binding="{Binding Product}"/>',
        '                            <DataGridTextColumn Header="Type"',
        '                                                Width="50"',
        '                                                Binding="{Binding Type}"/>',
        '                        </DataGrid.Columns>',
        '                    </DataGrid>',
        '                    <Grid Grid.Row="2">',
        '                        <Grid.ColumnDefinitions>',
        '                            <ColumnDefinition Width="80"/>',
        '                            <ColumnDefinition Width="*"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="80"/>',
        '                            <ColumnDefinition Width="80"/>',
        '                        </Grid.ColumnDefinitions>',
        '                        <Label Grid.Column="0"',
        '                               Content="Hostname"/>',
        '                        <TextBox Grid.Column="1"',
        '                                 Name="SystemNameText"/>',
        '                        <Image Grid.Column="2"',
        '                                 Name="SystemNameIcon"/>',
        '                        <Button Grid.Column="4"',
        '                                Content="Assign"',
        '                                IsEnabled="False"',
        '                                Name="SystemNameAssign"/>',
        '                    </Grid>',
        '                    <DataGrid Grid.Row="3"',
        '                              Name="SystemNetwork"',
        '                              ToolTip="Usable network compartments">',
        '                        <DataGrid.Columns>',
        '                            <DataGridTextColumn Header="Index"',
        '                                                Width="30"',
        '                                                Binding="{Binding Index}"/>',
        '                            <DataGridTextColumn Header="IfIndex"',
        '                                                Width="40"',
        '                                                Binding="{Binding InterfaceIndex}"/>',
        '                            <DataGridTextColumn Header="Alias"',
        '                                                Width="*"',
        '                                                Binding="{Binding InterfaceAlias}"/>',
        '                            <DataGridTextColumn Header="Network"',
        '                                                Width="2*"',
        '                                                Binding="{Binding Network}"/>',
        '                            <DataGridCheckBoxColumn Header="Dhcp"',
        '                                                    Width="40"',
        '                                                    Binding="{Binding Dhcp}"',
        '                                                    IsReadOnly="True"/>',
        '                            <DataGridCheckBoxColumn Header="Up"',
        '                                                    Width="40"',
        '                                                    Binding="{Binding Connected}"',
        '                                                    IsReadOnly="True"/>',
        '                        </DataGrid.Columns>',
        '                    </DataGrid>',
        '                    <Grid Grid.Row="4">',
        '                        <Grid.ColumnDefinitions>',
        '                            <ColumnDefinition Width="80"/>',
        '                            <ColumnDefinition Width="*"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="80"/>',
        '                            <ColumnDefinition Width="80"/>',
        '                        </Grid.ColumnDefinitions>',
        '                        <Label Grid.Column="0"',
        '                               Content="Network"/>',
        '                        <TextBox Grid.Column="1"',
        '                                 Name="NetworkText"/>',
        '                        <Image Grid.Column="2"',
        '                               Name="NetworkIcon"/>',
        '                        <Button Grid.Column="6"',
        '                                Name="NetworkRefresh"',
        '                                Content="Refresh"/>',
        '                    </Grid>',
        '                    <Grid Grid.Row="5">',
        '                        <Grid.ColumnDefinitions>',
        '                            <ColumnDefinition Width="80"/>',
        '                            <ColumnDefinition Width="*"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="80"/>',
        '                            <ColumnDefinition Width="80"/>',
        '                        </Grid.ColumnDefinitions>',
        '                        <Label Grid.Column="0"',
        '                               Content="Gateway"/>',
        '                        <TextBox Grid.Column="1"',
        '                                 Name="NetworkGatewayText"/>',
        '                        <Image Grid.Column="2"',
        '                               Name="NetworkGatewayIcon"/>',
        '                    </Grid>',
        '                    <Grid Grid.Row="6">',
        '                        <Grid.ColumnDefinitions>',
        '                            <ColumnDefinition Width="80"/>',
        '                            <ColumnDefinition Width="*"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="80"/>',
        '                            <ColumnDefinition Width="80"/>',
        '                        </Grid.ColumnDefinitions>',
        '                        <Label Grid.Column="0"',
        '                               Content="Dns[]"/>',
        '                        <TextBox Grid.Column="1"',
        '                                 Name="NetworkDnsText"/>',
        '                        <Image Grid.Column="2"',
        '                               Name="NetworkDnsIcon"/>',
        '                        <ComboBox Grid.Column="3"',
        '                                  Name="NetworkType">',
        '                            <ComboBoxItem Content="Static"/>',
        '                            <ComboBoxItem Content="Dhcp"/>',
        '                            <ComboBoxItem Content="-"/>',
        '                        </ComboBox>',
        '                        <Button Grid.Column="4"',
        '                                Name="NetworkAssign"',
        '                                Content="Assign"',
        '                                IsEnabled="False"/>',
        '                    </Grid>',
        '                </Grid>',
        '            </TabItem>',
        '            <TabItem Header="Features"',
        '                     Name="FeatureTab">',
        '                <Grid>',
        '                    <Grid.RowDefinitions>',
        '                        <RowDefinition Height="40"/>',
        '                        <RowDefinition Height="*"/>',
        '                    </Grid.RowDefinitions>',
        '                    <Grid Grid.Row="0">',
        '                        <Grid.ColumnDefinitions>',
        '                            <ColumnDefinition Width="90"/>',
        '                            <ColumnDefinition Width="*"/>',
        '                            <ColumnDefinition Width="40"/>',
        '                            <ColumnDefinition Width="40"/>',
        '                            <ColumnDefinition Width="100"/>',
        '                        </Grid.ColumnDefinitions>',
        '                        <ComboBox Grid.Column="0"',
        '                                  SelectedIndex="4">',
        '                            <ComboBoxItem Content="Main"',
        '                                          IsEnabled="False"/>',
        '                            <ComboBoxItem Content="WDS"',
        '                                          IsEnabled="False"/>',
        '                            <ComboBoxItem Content="IIS"',
        '                                          IsEnabled="False"/>',
        '                            <ComboBoxItem Content="Veridian"',
        '                                          IsEnabled="False"/>',
        '                            <ComboBoxItem Content="Custom"',
        '                                          IsEnabled="True"/>',
        '                        </ComboBox>',
        '                        <TextBox Grid.Column="1"',
        '                                 Name="FeatureName"',
        '                                 Text="&lt;Add/remove custom features&gt; (Off)"',
        '                                 IsEnabled="False"/>',
        '                        <Button Grid.Column="2"',
        '                                Content="+"',
        '                                Name="FeatureAdd"',
        '                                IsEnabled="False"/>',
        '                        <Button Grid.Column="3"',
        '                                Content="-"',
        '                                Name="FeatureRemove"',
        '                                IsEnabled="False"/>',
        '                        <Button Grid.Column="5"',
        '                                Content="Refresh"',
        '                                Name="FeatureRefresh"/>',
        '                    </Grid>',
        '                    <DataGrid Grid.Row="1"',
        '                              Name="FeatureList"',
        '                              ToolTip="Windows Server features to be installed">',
        '                        <DataGrid.Columns>',
        '                            <DataGridTextColumn Header="Type"',
        '                                                Width="60"',
        '                                                Binding="{Binding Type}"',
        '                                                CanUserSort="True"',
        '                                                IsReadOnly="True"/>',
        '                            <DataGridTextColumn Header="Name"',
        '                                                Width="*"',
        '                                                Binding="{Binding Name}"',
        '                                                CanUserSort="True"',
        '                                                IsReadOnly="True"',
        '                                                FontWeight="Bold"/>',
        '                            <DataGridTemplateColumn Header="Install" Width="50">',
        '                                <DataGridTemplateColumn.CellTemplate>',
        '                                    <DataTemplate>',
        '                                        <CheckBox IsEnabled="{Binding Enable}"',
        '                                                  IsChecked="{Binding Install}"',
        '                                                  Style="{StaticResource CheckBox_DG}"/>',
        '                                    </DataTemplate>',
        '                                </DataGridTemplateColumn.CellTemplate>',
        '                            </DataGridTemplateColumn>',
        '                        </DataGrid.Columns>',
        '                    </DataGrid>',
        '                </Grid>',
        '            </TabItem>',
        '            <TabItem Header="Mode"',
        '                     Name="ModeTab">',
        '                <Grid>',
        '                    <Grid.RowDefinitions>',
        '                        <RowDefinition Height="40"/>',
        '                        <RowDefinition Height="40"/>',
        '                        <RowDefinition Height="10"/>',
        '                        <RowDefinition Height="40"/>',
        '                        <RowDefinition Height="40"/>',
        '                    </Grid.RowDefinitions>',
        '                    <Grid Grid.Row="0"',
        '                          Name="ModeForestBox">',
        '                        <Grid.ColumnDefinitions>',
        '                            <ColumnDefinition Width="80"/>',
        '                            <ColumnDefinition Width="50"/>',
        '                            <ColumnDefinition Width="*"/>',
        '                        </Grid.ColumnDefinitions>',
        '                        <Label Grid.Column="0"',
        '                               Content="Forest"',
        '                               Style="{StaticResource LabelGray}"/>',
        '                        <ComboBox Grid.Column="1"',
        '                                  Name="ModeForest"',
        '                                  SelectedIndex="0">',
        '                            <ComboBox.ItemTemplate>',
        '                                <DataTemplate>',
        '                                    <TextBlock Text="{Binding Index}"',
        '                                               IsEnabled="{Binding Enabled}"/>',
        '                                </DataTemplate>',
        '                            </ComboBox.ItemTemplate>',
        '                        </ComboBox>',
        '                        <DataGrid Grid.Column="2"',
        '                                  Name="ModeForestExtension"',
        '                                  HeadersVisibility="None"',
        '                                  Margin="10">',
        '                            <DataGrid.Columns>',
        '                                <DataGridTextColumn Header="Name"',
        '                                                    Binding="{Binding Name}"',
        '                                                    Width="100"/>',
        '                                <DataGridTextColumn Header="DisplayName"',
        '                                                    Binding="{Binding DisplayName}"',
        '                                                    Width="*"/>',
        '                            </DataGrid.Columns>',
        '                        </DataGrid>',
        '                    </Grid>',
        '                    <Grid Grid.Row="1"',
        '                          Name="ModeDomainBox">',
        '                        <Grid.ColumnDefinitions>',
        '                            <ColumnDefinition Width="80"/>',
        '                            <ColumnDefinition Width="50"/>',
        '                            <ColumnDefinition Width="*"/>',
        '                        </Grid.ColumnDefinitions>',
        '                        <Label Grid.Column="0"',
        '                               Content="Domain"',
        '                               Style="{StaticResource LabelGray}"/>',
        '                        <ComboBox Grid.Column="1"',
        '                                  Name="ModeDomain"',
        '                                  SelectedIndex="0">',
        '                            <ComboBox.ItemTemplate>',
        '                                <DataTemplate>',
        '                                    <TextBlock Text="{Binding Index}"',
        '                                               IsEnabled="{Binding Enabled}"/>',
        '                                </DataTemplate>',
        '                            </ComboBox.ItemTemplate>',
        '                        </ComboBox>',
        '                        <DataGrid Grid.Column="2"',
        '                                  Name="ModeDomainExtension"',
        '                                  HeadersVisibility="None"',
        '                                  Margin="10">',
        '                            <DataGrid.Columns>',
        '                                <DataGridTextColumn Header="Name"',
        '                                                    Binding="{Binding Name}"',
        '                                                    Width="100"/>',
        '                                <DataGridTextColumn Header="DisplayName"',
        '                                                    Binding="{Binding DisplayName}"',
        '                                                    Width="*"/>',
        '                            </DataGrid.Columns>',
        '                        </DataGrid>',
        '                    </Grid>',
        '                    <Label Grid.Row="3"',
        '                           Content="(DSRM/Domain Services Restore Mode) Key: Safeguard this key"/>',
        '                    <Grid Grid.Row="4">',
        '                        <Grid.ColumnDefinitions>',
        '                            <ColumnDefinition Width="80"/>',
        '                            <ColumnDefinition Width="*"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="*"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="80"/>',
        '                        </Grid.ColumnDefinitions>',
        '                        <Button Grid.Column="0"',
        '                                Content="Clear"',
        '                                Name="DsrmClear"/>',
        '                        <PasswordBox Grid.Column="1"',
        '                                     Name="DsrmPasswordText"/>',
        '                        <Image Grid.Column="2"',
        '                               Name="DsrmPasswordIcon"/>',
        '                        <PasswordBox Grid.Column="3"',
        '                                     Name="DsrmConfirmText"/>',
        '                        <Image Grid.Column="4"',
        '                               Name="DsrmConfirmIcon"/>',
        '                        <Button Grid.Column="6"',
        '                                Content="Assign"',
        '                                Name="DsrmAssign"/>',
        '                    </Grid>',
        '                </Grid>',
        '            </TabItem>',
        '            <TabItem Header="Connection"',
        '                     Name="ConnectionTab">',
        '                <Grid Name="ConnectionBox" IsEnabled="False">',
        '                    <Grid.RowDefinitions>',
        '                        <RowDefinition Height="40"/>',
        '                        <RowDefinition Height="40"/>',
        '                        <RowDefinition Height="*"/>',
        '                        <RowDefinition Height="40"/>',
        '                        <RowDefinition Height="40"/>',
        '                        <RowDefinition Height="40"/>',
        '                    </Grid.RowDefinitions>',
        '                    <Grid Grid.Row="0" Name="ModeReplicationSourceDcBox">',
        '                        <Grid.ColumnDefinitions>',
        '                            <ColumnDefinition Width="80"/>',
        '                            <ColumnDefinition Width="*"/>',
        '                        </Grid.ColumnDefinitions>',
        '                        <Label    Grid.Column="0"',
        '                                  Content="Source"',
        '                                  Style="{StaticResource LabelGray}"/>',
        '                        <ComboBox Grid.Column="1" Name="ModeReplicationSourceDc"/>',
        '                    </Grid>',
        '                    <Grid Grid.Row="1" Name="ModeSiteNameBox">',
        '                        <Grid.ColumnDefinitions>',
        '                            <ColumnDefinition Width="80"/>',
        '                            <ColumnDefinition Width="*"/>',
        '                        </Grid.ColumnDefinitions>',
        '                        <Label    Grid.Column="0"',
        '                                  Content="Site"',
        '                                  Style="{StaticResource LabelGray}"/>',
        '                        <ComboBox Grid.Column="1"',
        '                                  Name="ModeSiteName"/>',
        '                    </Grid>',
        '                    <DataGrid Grid.Row="2"',
        '                              Name="ConnectionList"',
        '                              SelectionMode="Single">',
        '                        <DataGrid.Columns>',
        '                            <DataGridTextColumn Header="IpAddress"',
        '                                                Width="140"',
        '                                                Binding="{Binding IpAddress}"/>',
        '                            <DataGridTextColumn Header="DnsName"',
        '                                                Width="*"',
        '                                                Binding="{Binding DnsName}"/>',
        '                            <DataGridTextColumn Header="NetBios"',
        '                                                Width="140"',
        '                                                Binding="{Binding NetBios}"/>',
        '                        </DataGrid.Columns>',
        '                    </DataGrid>',
        '                    <Grid Grid.Row="3">',
        '                        <Grid.ColumnDefinitions>',
        '                            <ColumnDefinition Width="80"/>',
        '                            <ColumnDefinition Width="*"/>',
        '                            <ColumnDefinition Width="80"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="80"/>',
        '                        </Grid.ColumnDefinitions>',
        '                        <Label Grid.Column="0"',
        '                               Content="Server"/>',
        '                        <TextBox Grid.Column="1"',
        '                                 Name="ConnectionAddress"/>',
        '                        <TextBox Grid.Column="2"',
        '                                 Name="ConnectionPort"',
        '                                 TextAlignment="Left"',
        '                                 IsEnabled="True">389</TextBox>',
        '                        <Button Grid.Column="4"',
        '                                Name="ConnectionRefresh"',
        '                                Content="Refresh"/>',
        '                    </Grid>',
        '                    <Grid Grid.Row="4">',
        '                        <Grid.ColumnDefinitions>',
        '                            <ColumnDefinition Width="80"/>',
        '                            <ColumnDefinition Width="*"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="80"/>',
        '                        </Grid.ColumnDefinitions>',
        '                        <Label Grid.Column="0"',
        '                               Content="Username"/>',
        '                        <TextBox Grid.Column="1"',
        '                                 Name="ConnectionUsernameText"/>',
        '                        <Image Grid.Column="2"',
        '                               Name="ConnectionUsernameIcon"/>',
        '                        <Button Grid.Column="3"',
        '                                Name="ConnectionConnect"',
        '                                Content="Connect"/>',
        '                    </Grid>',
        '                    <Grid Grid.Row="5">',
        '                        <Grid.ColumnDefinitions>',
        '                            <ColumnDefinition Width="80"/>',
        '                            <ColumnDefinition Width="160"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="*"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="80"/>',
        '                        </Grid.ColumnDefinitions>',
        '                        <Button Grid.Column="0"',
        '                                Name="ConnectionClear"',
        '                                Content="Clear"/>',
        '                        <PasswordBox Grid.Column="1"',
        '                                     Name="ConnectionPasswordText"/>',
        '                        <Image Grid.Column="2"',
        '                               Name="ConnectionPasswordIcon"/>',
        '                        <PasswordBox Grid.Column="3"',
        '                                     Name="ConnectionConfirmText"/>',
        '                        <Image Grid.Column="4"',
        '                               Name="ConnectionConfirmIcon"/>',
        '                        <Button Grid.Column="5"',
        '                                Content="Assign"',
        '                                Name="ConnectionAssign"/>',
        '                    </Grid>',
        '                </Grid>',
        '            </TabItem>',
        '            <TabItem Header="Roles"',
        '                     Name="RoleTab">',
        '                <Grid>',
        '                    <Grid.RowDefinitions>',
        '                        <RowDefinition Height="40"/>',
        '                        <RowDefinition Height="40"/>',
        '                        <RowDefinition Height="40"/>',
        '                        <RowDefinition Height="40"/>',
        '                        <RowDefinition Height="40"/>',
        '                        <RowDefinition Height="40"/>',
        '                        <RowDefinition Height="40"/>',
        '                    </Grid.RowDefinitions>',
        '                    <Label Grid.Row="0"',
        '                           Content="Domain controller roles"/>',
        '                    <Grid Grid.Row="1">',
        '                        <Grid.ColumnDefinitions>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="32"/>',
        '                            <ColumnDefinition Width="*"/>',
        '                            <ColumnDefinition Width="32"/>',
        '                            <ColumnDefinition Width="*"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                        </Grid.ColumnDefinitions>',
        '                        <CheckBox Grid.Column="1"',
        '                                  Name="RoleInstallDns"/>',
        '                        <Label Grid.Column="2"',
        '                               Content="Install Dns"',
        '                               Style="{StaticResource LabelRed}"/>',
        '                        <CheckBox Grid.Column="3"',
        '                                  Name="RoleNoGlobalCatalog"/>',
        '                        <Label Grid.Column="4"',
        '                               Content="No Global Catalog"',
        '                               Style="{StaticResource LabelRed}"/>',
        '                    </Grid>',
        '                    <Grid Grid.Row="2">',
        '                        <Grid.ColumnDefinitions>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="32"/>',
        '                            <ColumnDefinition Width="*"/>',
        '                            <ColumnDefinition Width="32"/>',
        '                            <ColumnDefinition Width="*"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                        </Grid.ColumnDefinitions>',
        '                        <CheckBox Grid.Column="1"',
        '                                  Name="RoleCreateDnsDelegation"/>',
        '                        <Label Grid.Column="2"',
        '                               Content="Create Dns Delegation"',
        '                               Style="{StaticResource LabelRed}"/>',
        '                        <CheckBox Grid.Column="3"',
        '                                  Name="RoleCriticalReplicationOnly"/>',
        '                        <Label Grid.Column="4"',
        '                               Content="Critical Replication Only"',
        '                               Style="{StaticResource LabelRed}"/>',
        '                    </Grid>',
        '                    <Label Grid.Row="3"',
        '                           Content="Active Directory partition target paths"/>',
        '                    <Grid Grid.Row="4">',
        '                        <Grid.ColumnDefinitions>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="120"/>',
        '                            <ColumnDefinition Width="*"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                        </Grid.ColumnDefinitions>',
        '                        <Button Grid.Column="1"',
        '                                Name="PathDatabaseBrowse"',
        '                                Content="Database"/>',
        '                        <TextBox Grid.Column="2"',
        '                                 Name="PathDatabaseText"/>',
        '                        <Image Grid.Column="3"',
        '                               Name="PathDatabaseIcon"/>',
        '                    </Grid>',
        '                    <Grid Grid.Row="5">',
        '                        <Grid.ColumnDefinitions>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="120"/>',
        '                            <ColumnDefinition Width="*"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                        </Grid.ColumnDefinitions>',
        '                        <Button Grid.Column="1"',
        '                                Name="PathSysvolBrowse"',
        '                                Content="Sysvol"/>',
        '                        <TextBox Grid.Column="2"',
        '                                 Name="PathSysvolText"/>',
        '                        <Image Grid.Column="3"',
        '                               Name="PathSysvolIcon"/>',
        '                    </Grid>',
        '                    <Grid Grid.Row="6">',
        '                        <Grid.ColumnDefinitions>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="120"/>',
        '                            <ColumnDefinition Width="*"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                        </Grid.ColumnDefinitions>',
        '                        <Button Grid.Column="1"',
        '                                Name="PathLogBrowse"',
        '                                Content="Log"/>',
        '                        <TextBox Grid.Column="2"',
        '                                 Name="PathLogText"/>',
        '                        <Image Grid.Column="3"',
        '                               Name="PathLogIcon"/>',
        '                    </Grid>',
        '                </Grid>',
        '            </TabItem>',
        '            <TabItem Header="Names"',
        '                     Name="NameTab">',
        '                <Grid>',
        '                    <Grid.RowDefinitions>',
        '                        <RowDefinition Height="40"/>',
        '                        <RowDefinition Height="*"/>',
        '                        <RowDefinition Height="40"/>',
        '                        <RowDefinition Height="40"/>',
        '                        <RowDefinition Height="40"/>',
        '                        <RowDefinition Height="40"/>',
        '                        <RowDefinition Height="40"/>',
        '                        <RowDefinition Height="*"/>',
        '                    </Grid.RowDefinitions>',
        '                    <Label Grid.Row="0"',
        '                           Content="Command selection dictates which domain name fields are required"/>',
        '                    <Grid Grid.Row="2"',
        '                          Name="NameParentDomainBox">',
        '                        <Grid.ColumnDefinitions>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="120"/>',
        '                            <ColumnDefinition Width="*"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                        </Grid.ColumnDefinitions>',
        '                        <Label Grid.Column="1"',
        '                               Content="Parent Domain"',
        '                               Style="{StaticResource LabelGray}"/>',
        '                        <TextBox Grid.Column="2"',
        '                                 Name="NameParentDomainText"/>',
        '                        <Image Grid.Column="3"',
        '                               Name="NameParentDomainIcon"/>',
        '                    </Grid>',
        '                    <Grid Grid.Row="3"',
        '                          Name="NameDomainBox">',
        '                        <Grid.ColumnDefinitions>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="120"/>',
        '                            <ColumnDefinition Width="*"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                        </Grid.ColumnDefinitions>',
        '                        <Label Grid.Column="1"',
        '                               Content="Domain"',
        '                               Style="{StaticResource LabelGray}"/>',
        '                        <TextBox Grid.Column="2"',
        '                                 Name="NameDomainText"/>',
        '                        <Image Grid.Column="3"',
        '                               Name="NameDomainIcon"/>',
        '                    </Grid>',
        '                    <Grid Grid.Row="4"',
        '                          Name="NameNewDomainBox">',
        '                        <Grid.ColumnDefinitions>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="120"/>',
        '                            <ColumnDefinition Width="*"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                        </Grid.ColumnDefinitions>',
        '                        <Label Grid.Column="1"',
        '                               Content="New Domain"',
        '                               Style="{StaticResource LabelGray}"/>',
        '                        <TextBox Grid.Column="2"',
        '                                 Name="NameNewDomainText"/>',
        '                        <Image Grid.Column="3"',
        '                               Name="NameNewDomainIcon"/>',
        '                    </Grid>',
        '                    <Grid Grid.Row="5"',
        '                          Name="NameDomainNetBiosBox">',
        '                        <Grid.ColumnDefinitions>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="120"/>',
        '                            <ColumnDefinition Width="*"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                        </Grid.ColumnDefinitions>',
        '                        <Label Grid.Column="1"',
        '                               Content="NetBios"',
        '                               Style="{StaticResource LabelGray}"/>',
        '                        <TextBox Grid.Column="2"',
        '                                 Name="NameDomainNetBiosText"/>',
        '                        <Image Grid.Column="3"',
        '                               Name="NameDomainNetBiosIcon"/>',
        '                    </Grid>',
        '                    <Grid Grid.Row="6"',
        '                          Name="NameNewDomainNetBiosBox">',
        '                        <Grid.ColumnDefinitions>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="120"/>',
        '                            <ColumnDefinition Width="*"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                            <ColumnDefinition Width="25"/>',
        '                        </Grid.ColumnDefinitions>',
        '                        <Label Grid.Column="1"',
        '                               Content="New NetBios"',
        '                               Style="{StaticResource LabelGray}"/>',
        '                        <TextBox Grid.Column="2"',
        '                                 Name="NameNewDomainNetBiosText"/>',
        '                        <Image Grid.Column="3"',
        '                               Name="NameNewDomainNetBiosIcon"/>',
        '                    </Grid>',
        '                </Grid>',
        '            </TabItem>',
        '            <TabItem Header="Summary"',
        '                     Name="SummaryTab">',
        '                <Grid>',
        '                    <Grid.RowDefinitions>',
        '                        <RowDefinition Height="40"/>',
        '                        <RowDefinition Height="*"/>',
        '                    </Grid.RowDefinitions>',
        '                    <Label Grid.Row="0"',
        '                           Content="Issues preventing promotion"/>',
        '                    <DataGrid Grid.Row="1" Name="Summary">',
        '                        <DataGrid.Columns>',
        '                            <DataGridTextColumn Header="Name"',
        '                                                Binding="{Binding Name}"',
        '                                                Width="150"/>',
        '                            <DataGridTextColumn Header="Reason"',
        '                                                Binding="{Binding Reason}"',
        '                                                Width="*"/>',
        '                        </DataGrid.Columns>',
        '                    </DataGrid>',
        '                </Grid>',
        '            </TabItem>',
        '        </TabControl>',
        '        <Grid Grid.Row="2">',
        '            <Grid.ColumnDefinitions>',
        '                <ColumnDefinition Width="*"/>',
        '                <ColumnDefinition Width="*"/>',
        '                <ColumnDefinition Width="*"/>',
        '                <ColumnDefinition Width="*"/>',
        '            </Grid.ColumnDefinitions>',
        '            <Button Grid.Column="0"',
        '                    Name="Start"',
        '                    Content="_Start"/>',
        '            <Button Grid.Column="1"',
        '                    Name="Test"',
        '                    Content="_Test"/>',
        '            <Button Grid.Column="2"',
        '                    Name="Save"',
        '                    Content="Sa_ve"/>',
        '            <Button Grid.Column="3"',
        '                    Name="Load"',
        '                    Content="_Load"/>',
        '        </Grid>',
        '    </Grid>',
        '</Window>' -join "`n")
    }

    Enum FEDCPromoPhase
    {
        Initial
        Feature
        Promote
        Verify
    }

    # // ===============================================================
    # // | [InputObject.Controller]: Meant to instantiate an InputPath |
    # // ===============================================================

    Class InputObjectController
    {
        [Enum]                                                   $Phase
        [Nullable[UInt32]]                                     $Command
        [String]                                              $Hostname
        [System.Collections.Generic.Dictionary[String, Bool]] $Features
        [Nullable[UInt32]]                                  $ForestMode
        [Nullable[UInt32]]                                  $DomainMode
        [Nullable[UInt32]]                                  $DomainType
        [Object]                                                  $Dsrm
        [String]                                                $Source
        [String]                                                  $Site
        [Object]                                            $Credential
        [System.Collections.Generic.Dictionary[String, Bool]]    $Roles
        [System.Collections.Generic.Dictionary[String, String]]  $Paths
        [System.Collections.Generic.Dictionary[String, String]]  $Names
        InputObjectController()
        {
            $This.Features   = [System.Collections.Generic.Dictionary[String, Bool]]::New()
            $This.Roles      = [System.Collections.Generic.Dictionary[String, Bool]]::New()
            $This.Paths      = [System.Collections.Generic.Dictionary[String, String]]::New()
            $This.Names      = [System.Collections.Generic.Dictionary[String, String]]::New()

            $This.Clear()
        }
        Clear()
        {
            # Phase
            $This.Phase      = [FEDCPromoPhase]::Initial

            # Command / System
            $This.Command    = $Null
            $This.Hostname   = $Null

            # Features
            $This.Features.Clear()

            # Mode
            $This.ForestMode = $Null
            $This.DomainMode = $Null
            $This.DomainType = $Null
            $This.Dsrm       = $Null

            # Connection
            $This.Source     = $Null
            $This.Site       = $Null
            $This.Credential = $Null

            # Roles, Paths, Names
            $This.Roles.Clear()
            $This.Paths.Clear()
            $This.Names.Clear()
        }
        Save([Object]$Controller)
        {
            $This.Clear()

            # Phase
            $This.Phase    = $Controller.Phase

            # Command / System
            $This.Command  = $Controller.Profile.Command.Slot
            $This.Hostname = $Controller.System.Snapshot.ComputerName
            
            # Features
            ForEach ($Item in $Controller.Feature.Output)
            {
                $This.Features[$Item.Name] = [bool]$Item.Install
            }

            # Mode
            Switch ($This.Command)
            {
                0
                {
                    # Forest
                    $This.ForestMode = $Controller.Profile.Command.ForestMode.Selected
                    $This.DomainMode = $Controller.Profile.Command.DomainMode.Selected
                }
                {$_ -in 1,2}
                {
                    # Tree / Child
                    $This.DomainMode = $Controller.Profile.Command.DomainMode.Selected
                    $This.DomainType = $Controller.Profile.Command.DomainType.Selected
                }
            }

            $This.Dsrm       = $Controller.Dsrm.Object

            # Connection
            If ($This.Command -eq 3)
            {
                $xSource = $Controller.Profile.Get("ReplicationSourceDc")

                If ($xSource.State -eq 1)
                {
                    $This.Source = $xSource.Control.SelectedItem | % { @("<Any>";$_)[!!$_] }
                }
            }

            If ($This.Command -in 1, 2, 3)
            {
                $xSite = $Controller.Profile.Get("SiteName")

                If ($xSite.State -eq 1)
                {
                    $This.Site = $xSite.Control.SelectedItem
                }
            }

            $This.Credential = $Controller.Credential.Object

            ForEach ($Item in $Controller.Profile.Item | ? State)
            {
                Switch ($Item.Slot)
                {
                    Role { $This.Roles[$Item.DisplayName] =   [Bool]$Item.Value }
                    Path { $This.Paths[$Item.DisplayName] = [String]$Item.Value }
                    Name { $This.Names[$Item.DisplayName] = [String]$Item.Value }
                }
            }
        }
        Load([Object]$Controller, [String]$Path)
        {
            $This.Clear()

            $This.Import($Path)

            # Phase
            $Controller.Phase = $This.Phase

            # Command / System
            $Controller.SetProfile($This.Command)

            $Controller.Xaml.IO.SystemNameText.Text = $This.Hostname

            # Features
            ForEach ($Item in $Controller.Feature.Output)
            {
                If ($This.Features.ContainsKey($Item.Name))
                {
                    $Item.Install = $This.Features[$Item.Name]
                }
            }

            # Mode
            If ($Null -ne $This.ForestMode)
            {
                $Controller.SetForestMode($This.ForestMode)
            }

            If ($Null -ne $This.DomainMode)
            {
                $Controller.SetDomainMode($This.DomainMode)
            }

            If ($Null -ne $This.DomainType)
            {
                $Controller.SetDomainType($This.DomainType)
            }

            If ($Null -ne $This.Dsrm)
            {
                $Controller.Dsrm.Assign($This.Dsrm.Username, $This.Dsrm.Password)
            }

            # Connection
            ForEach ($Name in "ReplicationSourceDc", "SiteName")
            {
                $Value = Switch ($Name)
                {
                    ReplicationSourceDc { $This.Source }
                    SiteName            { $This.Site   }
                }

                If ($Null -ne $Value)
                {
                    $Control = $Controller.Profile.Get($Name).Control
                    
                    If (!$Control.Items.Contains($Value))
                    {
                        $Control.Items.Add($Value) | Out-Null
                    }

                    $Control.SelectedItem = $Value
                }
            }

            If ($Null -ne $This.Credential)
            {
                $Controller.Credential.Assign($This.Credential.UserName, $This.Credential.Password)
            }

            # Roles, Paths, Names
            ForEach ($Item in $Controller.Profile.Item | ? State)
            {
                Switch ($Item.Slot)
                {
                    Role
                    {
                        If ($This.Roles.ContainsKey($Item.DisplayName))
                        {
                            $Item.SetValue($This.Roles[$Item.DisplayName])
                        }
                    }
                    Path
                    {
                        If ($This.Paths.ContainsKey($Item.DisplayName))
                        {
                            $Item.SetValue($This.Paths[$Item.DisplayName])
                        }
                    }
                    Name
                    {
                        If ($This.Names.ContainsKey($Item.DisplayName))
                        {
                            $Item.SetValue($This.Names[$Item.DisplayName])
                        }
                    }
                }
            }
        }
        Export([String]$Path)
        {
            $Stream = [System.IO.MemoryStream]::New()

            Try
            {
                $Writer = [System.IO.BinaryWriter]::New($Stream)

                Try
                {
                    # Expiration
                    $Writer.Write([DateTime]::UtcNow.AddHours(24).Ticks)

                    $Writer.Write([UInt32]$This.Phase)

                    # Command / System
                    $This.WriteUInt32($Writer, $This.Command)
                    $This.WriteString($Writer, $This.Hostname)

                    # Features
                    $This.WriteDictionary($Writer, $This.Features)

                    # Mode
                    $This.WriteUInt32($Writer, $This.ForestMode)
                    $This.WriteUInt32($Writer, $This.DomainMode)
                    $This.WriteUInt32($Writer, $This.DomainType)
                    $This.WriteCredential($Writer, $This.Dsrm)

                    # Connection
                    $This.WriteString($Writer, $This.Source)
                    $This.WriteString($Writer, $This.Site)
                    $This.WriteCredential($Writer, $This.Credential)

                    # Roles / Paths / Names
                    $This.WriteDictionary($Writer, $This.Roles)
                    $This.WriteDictionary($Writer, $This.Paths)
                    $This.WriteDictionary($Writer, $This.Names)

                    $Writer.Flush()

                    $Encrypted = $This.Protect($Stream.ToArray())

                    [System.IO.File]::WriteAllBytes($Path, $Encrypted)
                }
                Finally
                {
                    $Writer.Dispose()
                }
            }
            Finally
            {
                $Stream.Dispose()
            }
        }
        Import([String]$Path)
        {
            $Encrypted = [System.IO.File]::ReadAllBytes($Path)
            $Bytes     = $This.Unprotect($Encrypted)
            $Stream    = [System.IO.MemoryStream]::New($Bytes, $False)

            Try
            {
                $Reader = [System.IO.BinaryReader]::New($Stream)

                Try
                {
                    # Validate expiration
                    $Expires = [DateTime]::New($Reader.ReadInt64(), [DateTimeKind]::Utc)

                    If ([DateTime]::UtcNow -ge $Expires)
                    {
                        Throw "FEDCPromo configuration has expired"
                    }

                    $This.Phase    = [FEDCPromoPhase]$Reader.ReadUInt32()

                    # Command / System
                    $This.Command  = $This.ReadUInt32($Reader)
                    $This.Hostname = $This.ReadString($Reader)

                    # Features
                    $xFeatures = $This.ReadDictionary($Reader)

                    ForEach ($Key in $xFeatures.Keys)
                    {
                        $This.Features[$Key] = [Bool]$xFeatures[$Key]
                    }

                    # Mode
                    $This.ForestMode = $This.ReadUInt32($Reader)
                    $This.DomainMode = $This.ReadUInt32($Reader)
                    $This.DomainType = $This.ReadUInt32($Reader)
                    $This.Dsrm       = $This.ReadCredential($Reader)

                    # Connection
                    $This.Source     = $This.ReadString($Reader)
                    $This.Site       = $This.ReadString($Reader)
                    $This.Credential = $This.ReadCredential($Reader)

                    # Roles
                    $xRoles = $This.ReadDictionary($Reader)

                    ForEach ($Key in $xRoles.Keys)
                    {
                        $This.Roles[$Key] = [Bool]$xRoles[$Key]
                    }

                    # Paths
                    $xPaths = $This.ReadDictionary($Reader)

                    ForEach ($Key in $xPaths.Keys)
                    {
                        $This.Paths[$Key] = [String]$xPaths[$Key]
                    }

                    # Names
                    $xNames = $This.ReadDictionary($Reader)

                    ForEach ($Key in $xNames.Keys)
                    {
                        $This.Names[$Key] = [String]$xNames[$Key]
                    }

                    If ($Stream.Position -ne $Stream.Length)
                    {
                        Throw "Unexpected data in FEDCPromo configuration."
                    }
                }
                Finally
                {
                    $Reader.Dispose()
                }
            }
            Finally
            {
                $Stream.Dispose()
                [Array]::Clear($Bytes, 0, $Bytes.Length)
            }
        }
        [Object] Scope()
        {
            return [System.Security.Cryptography.DataProtectionScope]::LocalMachine
        }
        [Byte[]] Protect([Byte[]]$Bytes)
        {
            return [System.Security.Cryptography.ProtectedData]::Protect($Bytes, $Null, $This.Scope())
        }
        [Byte[]] Unprotect([Byte[]]$Bytes)
        {
            return [System.Security.Cryptography.ProtectedData]::Unprotect($Bytes, $Null, $This.Scope())
        }
        [String] ReadString([System.IO.BinaryReader]$Reader)
        {
            If ($Reader.ReadBoolean())
            {
                Return $Reader.ReadString()
            }

            Return $Null
        }

        [Nullable[UInt32]] ReadUInt32([System.IO.BinaryReader]$Reader)
        {
            If ($Reader.ReadBoolean())
            {
                Return $Reader.ReadUInt32()
            }

            Return $Null
        }
        [Object] ReadDictionary([System.IO.BinaryReader]$Reader)
        {
            $Result = @{}
            $Count  = $Reader.ReadInt32()

            If ($Count -lt 0 -or $Count -gt 100000)
            {
                Throw "Invalid dictionary entry count."
            }

            For ($I = 0; $I -lt $Count; $I++)
            {
                $Key  = $Reader.ReadString()
                $Type = $Reader.ReadByte()

                Switch ($Type)
                {
                    1 { $Result[$Key] = $Reader.ReadBoolean() }
                    2 { $Result[$Key] = $This.ReadString($Reader) }
                    Default { Throw "Invalid dictionary value type." }
                }
            }

            Return $Result
        }
        [Object] ReadCredential([System.IO.BinaryReader]$Reader)
        {
            If (!$Reader.ReadBoolean())
            {
                Return $Null
            }

            $UserName = $This.ReadString($Reader)
            $Password = $This.ReadString($Reader)
            $Domain   = $This.ReadString($Reader)

            Return [System.Net.NetworkCredential]::New($UserName, $Password, $Domain)
        }
        WriteString([System.IO.BinaryWriter]$Writer, [String]$Value)
        {
            $Writer.Write($Null -ne $Value)

            If ($Null -ne $Value)
            {
                $Writer.Write($Value)
            }
        }
        WriteUInt32([System.IO.BinaryWriter]$Writer, [Nullable[UInt32]]$Value)
        {
            $Writer.Write($Null -ne $Value)

            If ($Null -ne $Value)
            {
                $Writer.Write([UInt32]$Value)
            }
        }
        WriteDictionary([System.IO.BinaryWriter]$Writer, [Object]$Dictionary)
        {
            $Writer.Write([Int32]$Dictionary.Count)

            ForEach ($Entry in $Dictionary.GetEnumerator())
            {
                $Writer.Write([String]$Entry.Key)

                If ($Entry.Value -is [Bool])
                {
                    $Writer.Write([Byte]1)
                    $Writer.Write([Bool]$Entry.Value)
                }
                Else
                {
                    $Writer.Write([Byte]2)
                    $This.WriteString($Writer, [String]$Entry.Value)
                }
            }
        }
        WriteCredential([System.IO.BinaryWriter]$Writer, [Object]$Credential)
        {
            $Writer.Write($Null -ne $Credential)

            If ($Null -ne $Credential)
            {
                $This.WriteString($Writer, $Credential.UserName)
                $This.WriteString($Writer, $Credential.Password)
                $This.WriteString($Writer, $Credential.Domain)
            }
        }
    }

    Class CredentialObject
    {
        [String]                         $Type
        [String]                     $Username
        [SecureString]               $Password
        [System.Net.NetworkCredential] $Object
        CredentialObject([string]$Type)
        {
            $This.Type = $Type
        }
        Assign([PSCredential]$Credential)
        {
            $This.Assign($Credential.Username, $Credential.Password)
        }
        Assign([String]$Username, [String]$PassString)
        {
            $This.Assign($Username, [System.Net.NetworkCredential]::New("", $PassString).SecurePassword)
        }
        Assign([String]$Username, [SecureString]$Password)
        {
            $This.Object   = [System.Net.NetworkCredential]::New($Username, $Password)
            $This.Username = $This.Object.Username
            $This.Password = $This.Object.SecurePassword
        }
        Clear()
        {
            $This.Object   = $Null
            $This.Username = $Null
            $This.Password = $Null
        }
        [Object] ToPsCredential()
        {
            return [PSCredential]::New($This.Username, $This.Password)
        }
    }

    # // =====================================================================
    # // | [Feature.Item]: Windows optional features slated for installation |
    # // =====================================================================

    Class FeatureItem
    {
        [UInt32]   $Index
        [String]    $Type
        [String]    $Name
        [Bool]     $State
        [Bool]    $Enable
        [Bool]   $Install
        [Bool]   $Restart
        FeatureItem([UInt32]$Index,[String]$Type,[String]$Name)
        {
            $This.Index   = $Index
            $This.Type    = $Type
            $This.Name    = $Name
        }
        FeatureItem([UInt32]$Index,[FeatureItem]$Item)
        {
            $This.Index   = $Index
            $This.Type    = $Item.Type
            $This.Name    = $Item.Name
            $This.State   = $Item.State
            $This.Enable  = $Item.Enable
            $This.Install = $Item.Install
            $This.Restart = $Item.Restart
        }
        Set([Object]$Feature)
        {
            $This.State   = $Feature.Installed
            $This.Enable  = $This.State -ne $True
            $This.Install = $This.State -ne $True
        }
        Toggle()
        {
            $This.Install         = !$This.Install
        }
        [String] ToString()
        {
            Return $This.Name
        }
    }
    
    # // ==================================================================
    # // | [Feature.Controller]: Creates a template for specific features |
    # // ==================================================================

    Class FeatureController
    {
        [String]     $Name
        [Object]   $Output
        FeatureController()
        {
            $This.Name       = "Feature"
            $This.Refresh()
        }
        FeatureController([Object]$Feature)
        {
            $This.Name       = "Feature"
            $This.Clear()
        }
        Clear()
        {
            $This.Output     = @( )
        }
        Refresh()
        {
            $This.Clear()
            $This.Output     = $This.GetTemplate()

            ForEach ($Feature in Get-WindowsFeature | ? Name -in $This.Output.Name)
            {
                $Item       = $This.Output | ? Name -eq $Feature.Name
                $Item.Set($Feature)
            }
        }
        [Object[]] Exfiltrate()
        {
            $List = [System.Collections.Generic.List[FeatureItem]]::New()

            ForEach ($Item in $This.Output | ? Name -ne Dns | ? Enable | ? Install)
            {
                $List.Add($This.FeatureItem([UInt32]$List.Count, $Item))
            }

            return $List.ToArray()
        }
        [Object] GetTemplate()
        {
            $Out = @( )

            ForEach ($Type in "Main", "WDS", "IIS", "Veridian")
            {
                $Slot        = Switch ($Type)
                {
                    Main     { $This.Main()     }
                    WDS      { $This.WDS()      }
                    IIS      { $This.IIS()      }
                    Veridian { $This.Veridian() }
                }
    
                ForEach ($Item in $Slot)
                {
                    $Out += $This.FeatureItem($Out.Count,$Type,$Item)
                }
            }
    
            Return $Out
        }
        [String[]] Main()
        {
            $Out = "AD-Domain-Services DHCP DNS GPMC ! !-AD-AdminCenter !-AD-PowerShell "+
            "!-AD-Tools !-ADDS !-ADDS-Tools !-DHCP !-DNS-Server !-Role-Tools" 
            
            Return $Out -Replace "!", "RSAT" -Split " "
        }
        [String[]] WDS()
        {
            $Out = "! !-AdminPack !-Deployment !-Transport"
            
            Return $Out -Replace "!", "WDS" -Split " "
        }
        [String[]] IIS()
        {
            $Out = "BITS BITS-IIS-Ext DSC-Service FS-SMBBW ManagementOData Net-Framework"+
            "-45-ASPNet Net-WCF-HTTP-Activation45 RSAT-BITS-Server WAS WAS-Config-APIs W"+
            "AS-Process-Model WebDAV-Redirector !HTTP-Errors !HTTP-Logging !HTTP-Redirec"+
            "t !HTTP-Tracing !App-Dev !AppInit !Asp-Net45 !Basic-Auth !Common-Http !Cust"+
            "om-Logging !DAV-Publishing !Default-Doc !Digest-Auth !Dir-Browsing !Filteri"+
            "ng !Health !Includes !Log-Libraries !Metabase !Mgmt-Console !Net-Ext45 !Per"+
            "formance !Request-Monitor !Security !Stat-Compression !Static-Content !Url-"+
            "Auth !WebServer !Windows-Auth !ISAPI-Ext !ISAPI-Filter !Server WindowsPower"+
            "ShellWebAccess"
            
            Return $Out -Replace "!", "Web-" -Split " "
        }
        [String[]] Veridian()
        {
            $Out = "! RSAT-!-Tools !-Tools !-PowerShell"
    
            Return $Out -Replace "!", "Hyper-V" -Split " "
        }
        [Object] FeatureItem([UInt32]$Index, [String]$Type, [String]$Name)
        {
            Return [FeatureItem]::New($Index, $Type, $Name)
        }
        [Object] FeatureItem([UInt32]$Index, [FeatureItem]$Item)
        {
            Return [FeatureItem]::New($Index, $Item)
        }
        [String] ToString()
        {
            Return "<FEDCPromo.FeatureController>"
        }
    }

    # // ==================================================================
    # // | [Windows.Server.Type]: Enum type meant for Forest/Domain modes |
    # // ==================================================================

    Enum WindowsServerType
    {
        Win2K
        Win2003
        Win2008
        Win2008R2
        Win2012
        Win2012R2
        Win2016
        Win2019
        Win2022
        Win2025
    }

    # // =================================================================
    # // | [Windows.Server.Item]: Item for detailing Windows Server mode |
    # // =================================================================

    Class WindowsServerItem
    {
        [UInt32]       $Index
        [String]        $Name
        [String] $DisplayName
        [UInt32]      $Enable = 1
        WindowsServerItem([String]$Name)
        {
            $This.Index       = [UInt32][WindowsServerType]::$Name
            $This.Name        = $Name
        }
        [String] ToString()
        {
            Return $This.DisplayName
        }
    }

    # // ==================================================
    # // | [Windows.Server.List]: List of the above items |
    # // ==================================================

    Class WindowsServerList
    {
        [String]     $Name
        [UInt32] $Selected
        [Object]   $Output
        WindowsServerList([String]$Name)
        {
            $This.Name   = $Name
            $This.Output = @( )

            ForEach ($Name in [System.Enum]::GetNames([WindowsServerType]))
            {
                $This.Add($Name)
            }
        }
        [Object] WindowsServerItem([String]$Name)
        {
            Return [WindowsServerItem]::New($Name)
        }
        Add([String]$Name)
        {
            $Item             = $This.WindowsServerItem($Name)
            $Item.DisplayName = Switch ($Item.Index)
            {
                0 { "Windows Server 2000"    }
                1 { "Windows Server 2003"    }
                2 { "Windows Server 2008"    }
                3 { "Windows Server 2008 R2" }
                4 { "Windows Server 2012"    }
                5 { "Windows Server 2012 R2" }
                6 { "Windows Server 2016"    }
                7 { "Windows Server 2019"    }
                8 { "Windows Server 2022"    }
                9 { "Windows Server 2025"    }
            }

            $This.Output     += $Item
        }
        SetMin([UInt32]$Index)
        {
            If ($Index -gt $This.Output.Count)
            {
                Throw "Invalid entry"
            }
                
            ForEach ($Item in $This.Output)
            {
                $Item.Enable = [UInt32]($Item.Index -ge $Index)
            }
        }
        [Object] Current()
        {
            Return $This.Output[$This.Selected]
        }
        [String] ToString()
        {
            Return "({0}) <FEDCPromo.WindowsServerList[{1}]>" -f $This.Output.Count, $This.Name
        }
    }

    # // =======================================================
    # // | [Profile.Type]: Enum type for profile Xaml controls |
    # // =======================================================

    Enum ProfileType
    {
        ForestMode
        DomainMode
        ReplicationSourceDc
        SiteName
        InstallDns
        CreateDnsDelegation
        CriticalReplicationOnly
        NoGlobalCatalog
        DatabasePath
        SysvolPath
        LogPath
        ParentDomainName
        DomainName
        DomainNetBiosName
        NewDomainName
        NewDomainNetBiosName
        SafeModeAdministratorPassword
        Confirm
    }

    # // ======================================================================
    # // | [Profile.Item]: Provides control over a profile (item/Xaml object) |
    # // ======================================================================

    Class ProfileItem
    {
        [UInt32]          $Index
        [String]           $Slot
        [UInt32]          $State
        [String]    $DisplayName
        [String]           $Name
        Hidden [Object] $Control
        [String]           $Type
        [String]       $Property
        [Object]          $Value
        [Bool]           $Retain
        [UInt32]          $Check = 0
        [String]         $Reason = "[!] Unset"
        ProfileItem([UInt32]$Index,[String]$Slot,[String]$DisplayName,[String]$Name,[Object]$Control)
        {
            $This.Index       = $Index
            $This.Slot        = $Slot
            $This.DisplayName = $DisplayName
            $This.Name        = $Name
            $This.Control     = $Control
            $This.Type        = $Control.GetType().Name
            $This.Property    = Switch ($This.Type)
            {
                ComboBox    { "SelectedIndex" }
                TextBox     {          "Text" }
                CheckBox    {     "IsChecked" }
                PasswordBox {      "Password" }
            }
            
            $This.Value    = $This.GetValue()
        }
        SetRetain([bool]$Value)
        {
            $This.Retain = $Value
        }
        [Object] GetValue()
        {
            Return $This.Control.$($This.Property)
        }
        SetValue([Object]$Value)
        {
            $This.Value                     = $Value

            if ($This.Type -eq "Name")
            {
                Write-Host "Control null: $($Null -eq $This.Control)"
                Write-Host "Property: $($This.Property)"
                Write-Host "Value: $Value"
            }

            $This.Control.$($This.Property) = $Value
        }
    }

    # // ===================================================================================
    # // | [ProfileBox.Type]: Enum type for boxes of objects that may need to be collapsed |
    # // ===================================================================================

    Enum ProfileBoxType
    {
        ForestModeBox
        DomainModeBox
        ReplicationSourceDcBox
        SiteNameBox
        ParentDomainNameBox
        DomainNameBox
        NewDomainNameBox
        DomainNetBiosNameBox
        NewDomainNetBiosNameBox
    }

    # // =====================================================================
    # // | [ProfileBox.Item]: Boxes of objects that may need to be collapsed |
    # // =====================================================================

    Class ProfileBoxItem
    {
        [UInt32]          $Index
        [String]           $Slot
        [UInt32]          $State
        [String]    $DisplayName
        [String]           $Name
        [String]           $Root
        Hidden [Object] $Control
        [String]           $Type
        [String]       $Property
        [Object]          $Value
        ProfileBoxItem([UInt32]$Index,[String]$Slot,[String]$DisplayName,[String]$Name,[Object]$Control)
        {
            $This.Index       = $Index
            $This.Slot        = $Slot
            $This.DisplayName = $DisplayName
            $This.Name        = $Name
            $This.Root        = $Name -Replace "Box", ""
            $This.Control     = $Control
            $This.Type        = $Control.GetType().Name
            $This.Property    = "Visibility"
            $This.Value       = $This.GetValue()
        }
        [Object] GetValue()
        {
            Return $This.Control.$($This.Property)
        }
        SetValue([Object]$Value)
        {
            $This.Value                     = $Value
            $This.Control.$($This.Property) = $Value
        }
    }

    # // ===================================================
    # // | [Command.Type]: Enum type for each command type |
    # // ===================================================

    Enum CommandType
    {
        Forest
        Tree
        Child
        Clone
    }

    # // ==============================================================================
    # // | [Domain.Type.Item]: Rides off of the CommandType enum to select DomainType |
    # // ==============================================================================

    Class DomainTypeItem
    {
        [UInt32] $Index
        [String]  $Name
        [String] $Value
        DomainTypeItem([String]$Name)
        {
            $This.Index = [UInt32][CommandType]::$Name
            $This.Name  = $Name
            $This.Value = @("-",$Name)[$Name -in "Tree","Child"]
        }
        [String] ToString()
        {
            Return $This.Name
        }
    }

    # // ==========================================================
    # // | [Domain.Type.List]: List of the above DomainType items |
    # // ==========================================================

    Class DomainTypeList
    {
        [String]     $Name
        [UInt32] $Selected
        [Object]   $Output
        DomainTypeList()
        {
            $This.Name   = "DomainType"
            $This.Output = @( )

            ForEach ($Name in [System.Enum]::GetNames([CommandType]))
            {
                $This.Add($Name)
            }
        }
        [Object] DomainTypeItem([String]$Name)
        {
            Return [DomainTypeItem]::New($Name)
        }
        Add([String]$Name)
        {
            $This.Output += $This.DomainTypeItem($Name)
        }
        [Object] Current()
        {
            Return $This.Output[$This.Selected]
        }
        [String] ToString()
        {
            Return "<FEDCPromo.DomainTypeList>"
        }
    }

    # // ===========================================================================
    # // | [Command.Type.Item]: Extends the CommandType enum with name/description |
    # // ===========================================================================

    Class CommandTypeItem
    {
        [UInt32]       $Index
        [String]        $Type
        [String]        $Name
        [String] $Description
        CommandTypeItem([UInt32]$Index,[String]$Type,[String]$Name,[String]$Description)
        {
            $This.Index       = $Index
            $This.Type        = $Type
            $This.Name        = $Name
            $This.Description = $Description
        }
        [String] ToString()
        {
            Return "<FEDCPromo.CommandTypeItem>"
        }
    }

    # // =======================================================================
    # // | [Command.Type.List]: A list of the available DC Promo command types |
    # // =======================================================================

    Class CommandTypeList
    {
        [String]     $Name
        [UInt32] $Selected
        [Object]   $Output
        CommandTypeList()
        {
            $This.Name = "Command"
            $This.Stage()
        }
        Clear()
        {
            $This.Output = @( )
        }
        Stage()
        {
            $This.Clear()

            ForEach ($Type in [System.Enum]::GetNames([CommandType]))
            {
                $X = Switch ($Type)
                {
                    Forest {           "Install-AddsForest" ,              "Creates a new Active Directory forest" }
                    Tree   {           "Install-AddsDomain" ,         "Creates a new Active Directory tree domain" }
                    Child  {           "Install-AddsDomain" ,        "Creates a new Active Directory child domain" }
                    Clone  { "Install-AddsDomainController" , "Adds a new domain controller to an existing domain" }
                }

                $This.Add($This.Index($Type),$Type,$X[0],$X[1])
            }
        }
        [Object] CommandTypeItem([UInt32]$Index,[String]$Type,[String]$Name,[String]$Description)
        {
            Return [CommandTypeItem]::New($Index,$Type,$Name,$Description)
        }
        [UInt32] Index([String]$Type)
        {
            Return [UInt32][CommandType]::$Type
        }
        Add([UInt32]$Index,[String]$Type,[String]$Name,[String]$Description)
        {
            $This.Output += $This.CommandTypeItem($Index,$Type,$Name,$Description)
        }
        [Object] Current()
        {
            Return $This.Output[$This.Selected]
        }
        [String] ToString()
        {
            Return "<FEDCPromo.CommandTypeList>"
        }
    }
    
    # // =============================================================
    # // | [Connection.Item]: Active Directory connection management |
    # // =============================================================

    Class ConnectionItem
    {
        [UInt32]             $Index
        [String]             $Label
        [String]         $IpAddress
        [String]           $DnsName
        [String]            $Domain
        [String]           $NetBios
        [PSCredential]  $Credential
        [Bool]            $Selected
        [Bool]           $Connected
        [Object]         $Directory
        [Object]          $Searcher
        [String]              $Site
        [String[]]        $Sitename
        [String[]]   $ReplicationDc
        ConnectionItem()
        {
            $This.Connected            = $False
        }
        ConnectionItem([UInt32]$Index,[String]$Label,[Object]$Dc)
        {
            $This.AssignTarget($Index, $Label, $Dc)
        }
        AssignTarget([UInt32]$Index,[String]$Label,[Object]$Target)
        {
            $This.Index     = $Index
            $This.Label     = $Label
            $This.IpAddress = $Target.IpAddress
            $This.DnsName   = $Target.DnsName
            $This.NetBios   = $Target.NetBios
            $This.AssignDomain($Target.DnsName)
        }
        AssignTarget([UInt32]$Index,[String]$Label,[string]$IpAddress,[String]$DnsName,[String]$Domain)
        {
            $This.Index     = $Index
            $This.Label     = $Label
            $This.IpAddress = $IpAddress
            $This.DnsName   = $DnsName
            $This.AssignDomain($Domain)
        }
        AssignCredential([PSCredential]$Credential)
        {
            $This.Credential = $Credential
        }
        AssignDomain([string]$Domain)
        {
            If ($Domain -match '^[^.]+\.(.+)$')
            {
                $This.Domain = $Matches[1]
            }
        }
        AddReplicationDcs([Object[]]$Dcs)
        {
            $This.ReplicationDC = @($Dcs.Node | % { try { [System.Net.Dns]::GetHostEntry($_).HostName } catch { } }) | Select-Object -Unique
        }
        [String] ToString()
        {
            Return "<FEDCPromo.Connection>"
        }
    }

    Class ConnectionManager
    {
        [Object[]]             $Dc
        [UInt32]         $Selected
        [UInt32]             $Port
        ConnectionManager()
        {
            $This.Port = 389
        }
        SetPort([UInt32]$Port)
        {
            $This.Port = $Port
        }
        [Object] Current()
        {
            If (!$This.Dc -or $This.Dc.Count -eq 0)
            {
                Return $Null
            }

            Return $This.Dc[$This.Selected]
        }
        Select([UInt32]$Index)
        {
            $Range = 0..($This.Dc.Count-1)

            If ($Index -notin $Range)
            {
                Throw "Invalid index, or no items to reference"
            }

            ForEach ($X in $Range)
            {
                $This.Dc[$X].Selected = $X -eq $Index
            }

            $This.Selected = $Index
        }
        Assign([Object[]]$Dc)
        {
            $This.Dc = @( )

            ForEach ($Item in $Dc)
            {
                $This.Dc += [ConnectionItem]::New($This.Dc.Count, "Domain Controller", $Item)
            }
        }
        [String] PullDomain([String]$Hostname)
        {
            Return $Hostname.Replace($Hostname.Split(".")[0],'').TrimStart(".")
        }
        [Object] DirectoryEntry([String]$Directory,[PSCredential]$Credential)
        {
            Return [System.DirectoryServices.DirectoryEntry]::New($Directory,
                                                                  $Credential.Username,
                                                                  $Credential.GetNetworkCredential().Password)
        }
        [Object] DirectorySearcher()
        {
            Return [System.DirectoryServices.DirectorySearcher]::New()
        }
        [Object] Resolve([String]$Target)
        {
            Return [System.Net.Dns]::Resolve($Target)
        }
        [String] GetDomain([String]$Hostname)
        {
            $Node         = $This.Resolve($Hostname)
            $HostID       = $Null
            $DomainID     = $Null
            $Temp         = $Null
            If ($Node)
            {
                $Temp     = $Node.Hostname.Split(".")[0]
                $HostID   = $This.Resolve($Temp)
                If ($HostID)
                {
                    $DomainID = $Hostname.Replace($Temp,"").TrimStart(".")
                }
                If (!$HostID)
                {
                    $DomainID = $HostID.Hostname
                }
            }
            Return $DomainID
        }
        Connect()
        {
            $Item = $This.Current()

            If (!$Item)
            {
                Throw "No domain controller selected"
            }

            If (!$Item.IpAddress -and !$Item.DnsName)
            {
                Throw "Selected domain controller has no connection address"
            }

            If (!$Item.Credential)
            {
                Throw "No credentials assigned to selected domain controller"
            }

            $Item.Connected = $False

            If ($Item.Searcher)
            {
                $Item.Searcher.Dispose()
                $Item.Searcher = $Null
            }

            If ($Item.Directory)
            {
                $Item.Directory.Dispose()
                $Item.Directory = $Null
            }

            $Item.Site          = $Null
            $Item.Sitename      = @()
            $Item.ReplicationDc = @()

            Try
            {
                $Address = @($Item.IpAddress;$Item.DnsName)[!!$Item.DnsName]

                If ($Item.Domain)
                {
                    $Path           = "LDAP://$($Address):$($This.Port)/CN=Partitions,CN=Configuration,DC=$($Item.Domain.Split('.') -join ',DC=')"

                    $Item.Directory = $This.DirectoryEntry($Path, $Item.Credential)

                    $Item.Directory.RefreshCache(@("distinguishedName"))

                    $Context        = [String]$Item.Directory.Properties["distinguishedName"].Value
                }
                Else
                {
                    $Path           = "LDAP://$($Address):$($This.Port)/RootDSE"
                    $Item.Directory = $This.DirectoryEntry($Path, $Item.Credential)

                    $Item.Directory.RefreshCache(@("defaultNamingContext","configurationNamingContext","dnsHostName"))

                    $Context        = [String]$Item.Directory.Properties["defaultNamingContext"].Value

                    If (!$Item.DnsName)
                    {
                        $Item.DnsName = [String]$Item.Directory.Properties["dnsHostName"].Value
                    }
                }

                If (!$Context)
                {
                    Throw "Domain naming context not returned"
                }

                $Array       = $Context -Split "," | ? { $_ -match "^DC=" } | % { $_ -replace "^DC=", "" }
                $Item.Domain = $Array -join "."

                $This.SearchDirectory()

                $Item.Connected = $True
            }
            Catch
            {
                If ($Item.Searcher)
                {
                    $Item.Searcher.Dispose()
                    $Item.Searcher = $Null
                }

                If ($Item.Directory)
                {
                    $Item.Directory.Dispose()
                    $Item.Directory = $Null
                }

                $Item.Connected = $False

                Throw
            }
        }
        [Object] SearchFilter([Object]$Item, [Object]$Root, [String]$Filter, [String[]]$Properties)
        {
            If (!$Item.Searcher)
            {
                $Item.Searcher = [System.DirectoryServices.DirectorySearcher]::New($Root)
                $Item.Searcher.PageSize = 1000
            }

            $Item.Searcher.Filter = $Filter
            $Item.Searcher.PropertiesToLoad.Clear()

            ForEach ($Property in $Properties)
            {
                [void]$Item.Searcher.PropertiesToLoad.Add($Property)
            }

            Return $Item.Searcher.FindAll()
        }
        SearchDirectory()
        {
            $Directory = $This.Current()

            If (!$Directory.Directory)
            {
                Throw "No active directory connection"
            }

            $Path = $Directory.Directory.Path.Replace("CN=Partitions,", "")
            $Root = $This.DirectoryEntry($Path, $Directory.Credential)

            # Discover Sites
            $Results = $This.SearchFilter($Directory, $Root, "(objectClass=site)",@("name"))
            Try
            {
                $Directory.Sitename = @()

                ForEach ($Result in $Results)
                {
                    If ($Result.Properties["name"].Count)
                    {
                        $Directory.SiteName += [String]$Result.Properties["name"][0]
                    }
                }
            }
            Finally
            {
                $Results.Dispose()
            }

            # Discover domain controllers
            $Results = $This.SearchFilter($Directory, $Root, "(objectClass=server)",@("dNSHostName","distinguishedName"))
            Try
            {
                $Out = @()
                $Directory.Site = $Null

                ForEach ($Result in $Results)
                {
                    If ($Result.Properties["dnshostname"].Count)
                    {
                        $Hostname = [String]$Result.Properties["dnshostname"][0]

                        $Out += $Hostname

                        If ($Hostname -eq $Directory.DnsName)
                        {
                            $Dn = [String]$Result.Properties["distinguishedname"][0]

                            If ($Dn -match 'CN=Servers,CN=([^,]+),CN=Sites,')
                            {
                                $Directory.Site = $Matches[1]
                            }
                        }
                    }
                }

                $Directory.ReplicationDc = @($Out | Select-Object -Unique | Sort-Object)
            }
            Finally
            {
                $Results.Dispose()
            }
        }
        [Object] Search([String]$Field)
        {
            Return @( ForEach ( $Item in $This.Result ) { $Item.Properties | ? $Field.ToLower() } )
        }
        [String] GetSiteName()
        {
            Return @( $This.Search("fsmoroleowner").fsmoroleowner.Split(",")[3].Split("=")[1] )
        }
        [String] GetNetBiosName()
        {
            Return @( $This.Search("netbiosname").netbiosname )
        }
    }

    # // ===================================================================
    # // | [Validation.Item]: A single object for (domain/type) validation |
    # // ===================================================================
    
    Class ValidationItem
    {
        [UInt32] $Index
        [String] $Type
        [String] $Value
        ValidationItem([UInt32]$Index,[String]$Type,[String]$Value)
        {
            $This.Index = $Index
            $This.Type  = $Type
            $This.Value = $Value
        }
        [String] ToString()
        {
            Return $This.Value
        }
    }

    # // ==========================================================
    # // | [Validation.Controller]: Contains all validation items |
    # // ==========================================================

    Class ValidationController
    {
        [String]   $Name
        [Object] $Output
        ValidationController()
        {
            $This.Name   = "Validation"
            $This.Stage()
        }
        Clear()
        {
            $This.Output = @( )
        }
        Stage()
        {
            $This.Clear()
            ForEach ($Name in "Reserved","Legacy","SecurityDescriptor")
            {
                $This.Load($Name)
            }
        }
        Load([String]$Name)
        {
            ForEach ($Item in $This.Item($Name))
            {
                $This.Add($Name,$Item)
            }
        }
        [Object] ValidationItem([UInt32]$Index,[String]$Type,[String]$Value)
        {
            Return [ValidationItem]::New($Index,$Type,$Value)
        }
        Add([String]$Type,[String]$Value)
        {
            $This.Output += $This.ValidationItem($This.Output.Count,$Type,$Value)
        }
        [Bool] Hostname([string]$Name)
        {
            Return $Name -match '^(?=.{1,15}$)[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?$' -and $Name -match '[A-Za-z]'
        }
        [Bool] IPv4([String]$Address)
        {
            $Value = [System.Net.IPAddress]$Null

            [Void][System.Net.IPAddress]::TryParse($Address, [Ref]$Value)

            Return $Value -and $Value.AddressFamily -eq [System.Net.Sockets.AddressFamily]::InterNetwork -and $Address -match '^(\d{1,3}\.){3}\d{1,3}$'
        }
        [Bool] Network([String]$Network)
        {
            If ($Network -notmatch '^(.+)/(\d{1,2})$')
            {
                Return $False
            }

            $Address = $Matches[1]
            $Prefix  = [UInt32]$Matches[2]

            Return $This.IPv4($Address) -and $Prefix -in 1..32
        }
        [Bool] Dns([String]$Dns)
        {
            If ([String]::IsNullOrWhiteSpace($Dns))
            {
                Return $False
            }

            ForEach ($Address in $Dns.Split(","))
            {
                If (!$This.IPv4($Address.Trim()))
                {
                    Return $False
                }
            }

            Return $True
        }
        [Bool] DirectoryPath([String]$Path)
        {
            If ([String]::IsNullOrWhiteSpace($Path))
            {
                Return $False
            }

            Try
            {
                $Full = [System.IO.Path]::GetFullPath($Path)

                If ($Full -ne $Path)
                {
                    Return $False
                }

                If ($Full -notmatch '^[A-Za-z]:\\')
                {
                    Return $False
                }

                $Root = [System.IO.Path]::GetPathRoot($Full)

                If (![System.IO.Directory]::Exists($Root))
                {
                    Return $False
                }

                Return $True
            }
            Catch
            {
                Return $False
            }
        }
        [String[]] Item([String]$Name)
        {
            $Item = Switch ($Name)
            {
                Reserved
                {
                    "ANONYMOUS;AUTHENTICATED USER;BATCH;BUILTIN;CREATOR GROUP;CREATOR GR"+
                    "OUP SERVER;CREATOR OWNER;CREATOR OWNER SERVER;DIALUP;DIGEST AUTH;IN"+
                    "TERACTIVE;INTERNET;LOCAL;LOCAL SYSTEM;NETWORK;NETWORK SERVICE;NT AU"+
                    "THORITY;NT DOMAIN;NTLM AUTH;NULL;PROXY;REMOTE INTERACTIVE;RESTRICTE"+
                    "D;SCHANNEL AUTH;SELF;SERVER;SERVICE;SYSTEM;TERMINAL SERVER;THIS ORG"+
                    "ANIZATION;USERS;WORLD"
                }
                Legacy
                {
                    "-GATEWAY;-GW;-TAC"
                }
                SecurityDescriptor
                {
                    "AN;AO;AU;BA;BG;BO;BU;CA;CD;CG;CO;DA;DC;DD;DG;DU;EA;ED;HI;IU;LA;LG;L"+
                    "S;LW;ME;MU;NO;NS;NU;PA;PO;PS;PU;RC;RD;RE;RO;RS;RU;SA;SI;SO;SU;SY;WD"
                }
            }
            
            Return $Item -Split ";"
        }
        [String] Password()
        {
            Return "(?=.*\d)(?=.*[a-z])(?=.*[A-Z])(?=.*[:punct:]).{10}"
        }
        [String] ToString()
        {
            Return "({0}) <FEDCPromo.ValidationController>" -f $This.Output.Count
        }
    }

    # // ========================================================================================
    # // | [Execution.Controller]: Provides a controller specifically meant for execution phase |
    # // ========================================================================================

    Class ExecutionController
    {
        [String]     $Name
        [Object]  $Summary
        [Object]  $Feature
        [Object]   $Result
        [UInt32]  $Restart
        [Object]   $Output
        ExecutionController()
        {
            $This.Name    = "Execution"
            $This.Clear("Summary")
            $This.Clear("Feature")
            $This.Clear("Result")
            $This.Clear("Output")
        }
        Clear([String]$Name)
        {
            Switch ($Name)
            {
                Summary { $This.Summary = @( ) }
                Feature { $This.Feature = @( ) }
                Result  { $This.Result  = @( ) }
                Output  { $This.Output  = @{ } }
            }
        }
        Assign([Object[]]$Feature)
        {
            $This.Feature = @($Feature)
        }
        [SecureString] Password([String]$String)
        {
            Return $String | ConvertTo-SecureString -AsPlainText -Force
        }
        [String] ToString()
        {
            Return "<FEDCPromo.ExecutionController>"
        }
    }

    # // =========================================================================================
    # // | [Command.Controller]: Controller for (command/domain) type, and (forest/domain) modes |
    # // =========================================================================================

    Class CommandController
    {
        [String]       $Name
        [UInt32]       $Slot = 0
        [Object]    $Command
        [Object] $DomainType
        [Object] $ForestMode
        [Object] $DomainMode
        CommandController()
        {
            $This.Name       = "CommandController"
            $This.Command    = $This.New("Command")
            $This.DomainType = $This.New("DomainType")
            $This.ForestMode = $This.New("ForestMode")
            $This.DomainMode = $This.New("DomainMode")
        }
        [Object] New([String]$Name)
        {
            $Item = Switch ($Name)
            {
                Command     {   [CommandTypeList]::New()             }
                DomainType  {    [DomainTypeList]::New()             }
                ForestMode  { [WindowsServerList]::New("ForestMode") }
                DomainMode  { [WindowsServerList]::New("DomainMode") }
            }

            Return $Item
        }
        SetCommand([UInt32]$Index)
        {
            $This.Slot                = $Index
            $This.Command.Selected    = $Index
            $This.DomainType.Selected = $Index
        }
        [Object] Get([String]$Name)
        {
            $Item = Switch ($Name)
            {
                Command    { $This.Command    }
                DomainType { $This.DomainType }
                ForestMode { $This.ForestMode }
                DomainMode { $This.DomainMode }
            }

            Return $Item
        }
        SetForestMode([UInt32]$Index)
        {
            $This.ForestMode.Selected = $Index
        }
        SetDomainMode([UInt32]$Index)
        {
            $This.DomainMode.Selected = $Index
        }
        SetDomainType([UInt32]$Index)
        {
            $This.DomainType.Selected = $Index
        }
        [Object] Current()
        {
            return $This.Command.Current()
        }
        [Object] CurrentDomainType()
        {
            return $This.DomainType.Current()
        }
        [Object] CurrentForestMode()
        {
            return $This.ForestMode.Current()
        }
        [Object] CurrentDomainMode()
        {
            return $This.DomainMode.Current()
        }
        [String] ToString()
        {
            Return "<FEDCPromo.CommandController>"
        }
    }
    
    # // =================================================================
    # // | [Profile.Controller]: Provides control over all profile items |
    # // =================================================================

    Class ProfileController
    {
        [Int32]        $Index
        [Object]        $Xaml
        [Bool]       $Staging
        [Object]     $Command
        [String]        $Type
        [String]        $Name
        [String] $Description
        [Object]        $Item
        [Object]         $Box
        [Object]        $Icon
        [Object]         $Max
        [Object]  $Validation
        [Object]  $Connection
        [Object]     $Summary
        ProfileController([Object]$Xaml)
        {
            $This.Command    = [CommandController]::New()
            $This.Validation = [ValidationController]::New()
            $This.AssignXaml($Xaml)

            $This.Refresh()
        }
        AssignIcon([Object]$Module)
        {
            $This.Icon = @($Module._Control("failure.png").Fullname, $Module._Control("success.png").Fullname)
        }
        AssignXaml([Object]$Xaml)
        {
            $This.Xaml = $Xaml
        }
        AssignCommand([UInt32]$Index)
        {
            $This.Command.SetCommand($Index)
            
            $xCommand                 = $This.Command.Current()

            $This.Index               = $xCommand.Index
            $This.Type                = $xCommand.Type
            $This.Name                = $xCommand.Name
            $This.Description         = $xCommand.Description

            $This.Xaml.Get("CommandSlot").SelectedIndex = $This.Index

            $This.Reset($This.Xaml.Get("Command"), $This.Current("Command"))
        }
        AssignConnection([Object]$Connection)
        {
            $This.Connection = $Connection
        }
        Reset([Object]$xSender, [Object]$Object)
        {
            $xSender.Items.Clear()

            ForEach ($Item in $Object)
            {
                $xSender.Items.Add($Item)
            }
        }
        Clear()
        {
            $This.Item   = @( )
            $This.Box    = @( )
        }
        [void] Add([String]$Slot, [String]$DisplayName, [String]$Name, [Object]$Control)
        {
            $This.Item += $This.ProfileItem($This.Item.Count, $Slot, $DisplayName, $Name, $Control)
        }
        [void] AddBox([String]$Slot, [String]$DisplayName, [String]$Name, [Object]$Control)
        {
            $This.Box  += $This.ProfileBoxItem($This.Box.Count, $Slot, $DisplayName, $Name, $Control)
        }
        [Object] Get([String]$Name)
        {
            Return $This.Item | ? { $_.Name -eq $Name -or $_.DisplayName -eq $Name }
        }
        [String[]] ProfileType([String]$Name)
        {
            Return [System.Enum]::GetNames($Name)
        }
        SetProfile([UInt32]$Index)
        {
            $This.ToggleStaging()

            Try
            {
                $This.AssignCommand($Index)

                ForEach ($Item in $This.Item)
                {
                    $Item.State = Switch ($Item.DisplayName)
                    {
                        ForestMode                    { @(1,0,0,0)[$Index] }
                        DomainMode                    { @(1,1,1,0)[$Index] }
                        ReplicationSourceDc           { @(0,0,0,1)[$Index] }
                        SiteName                      { @(0,1,1,1)[$Index] }
                        InstallDns                    { @(1,1,1,1)[$Index] }
                        CreateDnsDelegation           { @(1,1,1,1)[$Index] }
                        CriticalReplicationOnly       { @(0,0,0,1)[$Index] }
                        NoGlobalCatalog               { @(0,1,1,1)[$Index] }
                        DatabasePath                  { @(1,1,1,1)[$Index] }
                        SysvolPath                    { @(1,1,1,1)[$Index] }
                        LogPath                       { @(1,1,1,1)[$Index] }
                        ParentDomainName              { @(0,1,1,0)[$Index] }
                        DomainName                    { @(1,0,0,1)[$Index] }
                        DomainNetBiosName             { @(1,0,0,0)[$Index] }
                        NewDomainName                 { @(0,1,1,0)[$Index] }
                        NewDomainNetBiosName          { @(0,1,1,0)[$Index] }
                        SafeModeAdministratorPassword { @(1,1,1,1)[$Index] }
                        Confirm                       { @(1,1,1,1)[$Index] }
                    }

                    $Item.Control.IsEnabled = [Bool]$Item.State

                    If (!$Item.Retain)
                    {
                        $Value = Switch ($Item.Slot)
                        {
                            Mode
                            {
                                Switch ($Item.DisplayName)
                                {
                                    ForestMode { $This.Command.ForestMode.Selected }
                                    DomainMode { $This.Command.DomainMode.Selected }
                                    Default    { 0 }
                                }
                            }
                            Role
                            {
                                Switch ($Item.DisplayName)
                                {
                                    InstallDns              { @(1,1,1,1)[$Index] }
                                    CreateDnsDelegation     { @(0,0,1,0)[$Index] }
                                    CriticalReplicationOnly { @(0,0,0,0)[$Index] }
                                    NoGlobalCatalog         { @(0,0,0,0)[$Index] }
                                }
                            }
                            Path
                            {
                                Switch ($Item.DisplayName)
                                {
                                    DatabasePath { "{0}\NTDS"   -f $This.SystemRoot() }
                                    SysvolPath   { "{0}\SYSVOL" -f $This.SystemRoot() }
                                    LogPath      { "{0}\NTDS"   -f $This.SystemRoot() }
                                }
                            }
                            Name
                            {
                                Switch ($Item.DisplayName)
                                {
                                    ParentDomainName     { "<Enter Domain Name> or <Credential>" }
                                    DomainName           { "<Enter Domain Name> or <Credential>" }
                                    DomainNetBiosName    { "<Enter NetBIOS Name> or <Credential>" }
                                    NewDomainName        { "<Enter New Domain Name>" }
                                    NewDomainNetBiosName { "<Enter New NetBIOS Name>" }
                                }
                            }
                            Pass
                            {
                                $Null
                            }
                        }

                        $Item.SetValue($Value)

                        $Item.Check = 0
                        $Item.Reason = "[!] Unset"

                        If ($Item.Slot -eq "Path")
                        {
                            $Item.Check = 1
                            $Item.Reason = "[+] Passed"
                        }
                    }

                    $xBox = $This.Box | ? DisplayName -eq "$($Item.DisplayName)Box"

                    If ($xBox)
                    {
                        $xBox.State = $Item.State
                        $xBox.SetValue(@("Collapsed","Visible")[$Item.State])
                    }
                }

                $This.Xaml.Get("ConnectionBox").IsEnabled = $Index -gt 0
            }
            Finally
            {
                $This.ToggleStaging()
            }
        }
        [Object] Current([string]$Name)
        {
            $xItem = Switch ($Name)
            {
                Command    { $This.Command.Current()            }
                DomainType { $This.Command.DomainType.Current() }
                ForestMode { $This.Command.ForestMode.Current() }
                DomainMode { $This.Command.DomainMode.Current() }
            }

            return $xItem
        }
        [Object] Current()
        {
            return $This.Command.Current()
        }
        SetServer([UInt32]$Server)
        {
            ForEach ($Name in "ForestMode", "DomainMode")
            {
                $xItem          = $This.Command.$Name
                $xItem.Selected = $Server
                $xItem.SetMin($Server)
            }

            $This.SetForestMode($Server)
            $This.SetDomainMode($Server)
        }
        SetDomainType([UInt32]$Index)
        {
            $This.Command.SetDomainType($Index)
        }
        [Object] CurrentDomainType()
        {
            return $This.Command.CurrentDomainType()
        }
        SetForestMode([UInt32]$Index)
        {
            $This.Command.SetForestMode($Index)

            $This.Get("ForestMode").SetValue($This.CurrentForestMode().Index)
        }
        [Object] CurrentForestMode()
        {
            return $This.Command.CurrentForestMode()
        }
        SetDomainMode([UInt32]$Index)
        {
            $This.Command.SetDomainMode($Index)

            $This.Get("DomainMode").SetValue($This.CurrentDomainMode().Index)
        }
        [Object] CurrentDomainMode()
        {
            return $This.Command.CurrentDomainMode()
        }
        ToggleStaging()
        {
            $This.Staging = !$This.Staging
        }
        Stage([string]$Id, [Object]$Xaml)
        {
            Switch ($Id)
            {
                ProfileType
                {
                    ForEach ($DisplayName in $This.ProfileType("ProfileType"))
                    {
                        $Token = Switch ($DisplayName)
                        {
                            ForestMode                    { "Mode", "ModeForest"                  }
                            DomainMode                    { "Mode", "ModeDomain"                  }
                            SafeModeAdministratorPassword { "Pass", "DsrmPasswordText"            }
                            Confirm                       { "Pass", "DsrmConfirmText"             }
                            InstallDns                    { "Role", "RoleInstallDns"              }
                            CreateDnsDelegation           { "Role", "RoleCreateDnsDelegation"     }
                            CriticalReplicationOnly       { "Role", "RoleCriticalReplicationOnly" }
                            NoGlobalCatalog               { "Role", "RoleNoGlobalCatalog"         }
                            DatabasePath                  { "Path", "PathDatabaseText"            }
                            SysvolPath                    { "Path", "PathSysvolText"              }
                            LogPath                       { "Path", "PathLogText"                 }
                            ParentDomainName              { "Name", "NameParentDomainText"        }
                            DomainName                    { "Name", "NameDomainText"              }
                            DomainNetBiosName             { "Name", "NameDomainNetBiosText"       }
                            NewDomainName                 { "Name", "NameNewDomainText"           }
                            NewDomainNetBiosName          { "Name", "NameNewDomainNetBiosText"    }
                            ReplicationSourceDc           { "Mode", "ModeReplicationSourceDc"     }
                            SiteName                      { "Mode", "ModeSiteName"                }
                        }

                        $Slot  = $Token[0]
                        $xName = $Token[1]
            
                        $This.Add($Slot, $DisplayName, $xName, $Xaml.Get($xName))
                    }
                }
                ProfileBox
                {
                    ForEach ($DisplayName in $This.ProfileType("ProfileBoxType"))
                    {
                        $Token = Switch ($DisplayName)
                        {
                            ForestModeBox           { "Mode", "ModeForestBox"              }
                            DomainModeBox           { "Mode", "ModeDomainBox"              }
                            ReplicationSourceDcBox  { "Mode", "ModeReplicationSourceDcBox" }
                            SiteNameBox             { "Mode", "ModeSiteNameBox"            }
                            ParentDomainNameBox     { "Name", "NameParentDomainBox"        }
                            DomainNameBox           { "Name", "NameDomainBox"              }
                            DomainNetBiosNameBox    { "Name", "NameDomainNetBiosBox"       }
                            NewDomainNameBox        { "Name", "NameNewDomainBox"           }
                            NewDomainNetBiosNameBox { "Name", "NameNewDomainNetBiosBox"    }
                        }

                        $Slot  = $Token[0]
                        $xName = $Token[1]

                        $This.AddBox($Slot, $DisplayName, $xName, $Xaml.Get($xName))
                    }
                }
            }
        }
        Refresh()
        {
            $This.Clear()

            $This.Stage("ProfileType", $This.Xaml)
            $This.Stage("ProfileBox",  $This.Xaml)

            ForEach ($Item in $This.Item | ? Slot -eq "Pass")
            {
                $Item.SetRetain($True)
            }

            $This.Max    = @{

                Name     = ($This.Item.Name     | Sort-Object Length)[-1]
                Type     = ($This.Item.Type     | Sort-Object Length)[-1]
                Property = ($This.Item.Property | Sort-Object Length)[-1]
            }
        }
        [String] ProfileControlStatus([Object]$Item)
        {
            $Line = "[{0}] {1:d2} {2} {3} {4} {5} {6}" 
            
            Return $Line -f @(" ","X")[$Item.State],
                            $Item.Index, 
                            $Item.Slot, 
                            $Item.Name.PadRight($This.Max.Name.Length, " "),
                            $Item.Type.PadRight($This.Max.Type.Length, " "),
                            $Item.Property.PadRight($This.Max.Property.Length, " "),
                            $Item.Value
        }
        [String] DefaultText([String]$Name)
        {
            return @(Switch ($Name)
            {
                ParentDomainName     { "<Enter Domain Name> or <Credential>"  }
                DomainName           { "<Enter Domain Name> or <Credential>"  }
                DomainNetBiosName    { "<Enter NetBios Name> or <Credential>" }
                NewDomainName        { "<Enter New Domain Name>"              }
                NewDomainNetBiosName { "<Enter New NetBios Name>"             }
            })
        }
        Toggle([String]$Name)
        {
            $xItem = $This.Get($Name)

            If ($xItem.Type -eq "CheckBox")
            {
                $xItem.SetValue(!$xItem.GetValue())
            }
        }
        Validate([Object]$Item, [String]$Reason)
        {
            If ($Item.Type -in "TextBox", "PasswordBox")
            {
                $Item.Check  = [UInt32]($Reason -eq "[+] Passed")
                $Item.Reason = $Reason
            }
        }
        CheckItem([String]$Type, [Object]$Item)
        {
            $X = $Null

            If ([String]::IsNullOrWhiteSpace($Item.Value))
            {
                $This.Validate($Item, "[!] Empty input")
                Return
            }

            Switch ($Type)
            {
                Domain
                {
                    If ($Item.Value.Length -lt 2 -or $Item.Value.Length -gt 63)
                    {
                        $X = "[!] Length not between 2 and 63 characters"
                    }
                    ElseIf ($Item.Value -in $This.Reserved())
                    {
                        $X = "[!] Entry is in reserved words list"
                    }
                    ElseIf ($Item.Value -in $This.Legacy())
                    {
                        $X = "[!] Entry is in the legacy words list"
                    }
                    ElseIf ($Item.Value -notmatch "([\.\-0-9a-zA-Z])")
                    { 
                        $X = "[!] Invalid characters"
                    }
                    ElseIf ($Item.Value[0,-1] -match '^[.-]|[.-]$')
                    {
                        $X = "[!] First/Last Character cannot be a '.' or '-'"
                    }
                    ElseIf ($Item.Value.Split(".").Count -lt 2)
                    {
                        $X = "[!] Single label domain names are disabled"
                    }
                    ElseIf ($Item.Value.Split('.')[-1] -notmatch "\w")
                    {
                        $X = "[!] Top Level Domain must contain a non-numeric"
                    }
                    Else
                    {
                        $X = "[+] Passed"
                    }
                }
                NetBios
                {
                    If ($This.Connection -and $Item.Value -eq $This.Connection.NetBios)
                    {
                        $X = "[!] New NetBIOS ID cannot be the same as the parent domain NetBIOS"
                    }
                    ElseIf ($Item.Value.Length -lt 1 -or $Item.Value.Length -gt 15)
                    {
                        $X = "[!] Length not between 1 and 15 characters"
                    }
                    ElseIf ($Item.Value -in $This.Reserved())
                    {
                        $X = "[!] Entry is in reserved words list"
                    }
                    ElseIf ($Item.Value -in $This.Legacy())
                    {
                        $X = "[!] Entry is in the legacy words list"
                    }
                    ElseIf ($Item.Value -notmatch "([\.\-0-9a-zA-Z])")
                    { 
                        $X = "[!] Invalid characters"
                    }
                    ElseIf ($Item.Value[0,-1] -match "(\W)")
                    {
                        $X = "[!] First/Last Character cannot be a '.' or '-'"
                    }                        
                    ElseIf ($Item.Value -match "\.")
                    {
                        $X = "[!] NetBIOS cannot contain a '.'"
                    }
                    ElseIf ($Item.Value -in $This.SecurityDescriptor())
                    {
                        $X = "[!] Matches a security descriptor"
                    }
                    Else
                    {
                        $X = "[+] Passed"
                    }
                }
                Tree
                {
                    If ($Item.Value -match [Regex]::Escape($This.Get("ParentDomainName").Value))
                    {
                        $X = "[!] Cannot be a (child/host) of the parent"
                    }
                    ElseIf ($Item.Value.Split(".").Count -lt 2)
                    {
                        $X = "[!] Single label domain names are disabled"
                    }
                    ElseIf ($Item.Value.Split('.')[-1] -notmatch "\w")
                    {
                        $X = "[!] Top Level Domain must contain a non-numeric"
                    }
                    ElseIf ($Item.Value.Length -lt 2 -or $Item.Value.Length -gt 63)
                    {
                        $X = "[!] Length not between 2 and 63 characters"
                    }
                    ElseIf ($Item.Value -in $This.Reserved())
                    {
                        $X = "[!] Entry is in reserved words list"
                    }
                    ElseIf ($Item.Value -in $This.Legacy())
                    {
                        $X = "[!] Entry is in the legacy words list"
                    }
                    ElseIf ($Item.Value -notmatch "([\.\-0-9a-zA-Z])")
                    { 
                        $X = "[!] Invalid characters"
                    }
                    ElseIf ($Item.Value[0,-1] -match "(\W)")
                    {
                        $X = "[!] (First/Last) character cannot be either: (./-)"
                    }
                    Else
                    {
                        $X = "[+] Passed"
                    }
                }
                Child
                {
                    If ($Item.Value -notmatch ".$($This.Get("ParentDomainName").Value)")
                    {
                        $X = "[!] Must be a (child/host) of the parent"
                    }
                    ElseIf ($Item.Value.Length -lt 2 -or $Item.Value.Length -gt 63)
                    {
                        $X = "[!] Length not between (2-63) characters"
                    }
                    ElseIf ($Item.Value -in $This.Reserved())
                    {
                        $X = "[!] Entry is reserved"
                    }
                    ElseIf ($Item.Value -in $This.Legacy())
                    {
                        $X = "[!] Entry is legacy"
                    }
                    ElseIf ($Item.Value -notmatch "([\.\-0-9a-zA-Z])")
                    {
                        $X = "[!] Invalid characters"
                    }
                    ElseIf ($Item.Value[0,-1] -match "(\W)")
                    {
                        $X = "[!] (First/Last) character cannot be either: (./-)"
                    }
                    Else
                    {
                        $X = "[+] Passed"
                    }
                }
            }

            $This.Validate($Item, $X)
        }
        Check([String]$Name)
        {
            $xItem       = $This.Get($Name)

            If (!$xItem -or !$xItem.State)
            {
                Return
            }

            $xItem.Value = $xItem.Control.Text
            $xIcon       = $This.Xaml.Get(($xItem.Name -Replace "Text$", "Icon"))

            Switch ($xItem.State)
            {
                0
                {
                    $xItem.Control.Visibility = "Collapsed"
                    $xIcon.Source              = $Null
                    $xIcon.Tooltip             = $Null
                    $xIcon.Visibility          = "Collapsed"
                }
                1
                {
                    Switch ($Name)
                    {
                        {$_ -in "DatabasePath", "SysvolPath", "LogPath"}
                        {
                            $Valid = $This.Validation.DirectoryPath($xItem.Value)

                            $xItem.Check  = [UInt32]$Valid
                            $xItem.Reason = @("[!] Invalid directory path", "[+] Passed")[$xItem.Check]
                        }
                        {$_ -in "ParentDomainName", "DomainName"}
                        { 
                            $This.CheckItem("Domain", $xItem) 
                        }
                        {$_ -in "DomainNetBiosName", "NewDomainNetBiosName"}
                        {
                            $This.CheckItem("NetBios", $xItem)
                        }
                        {$_ -eq "NewDomainName" -and $This.Command.Slot -eq 1}
                        {
                            $This.CheckItem("Tree", $xItem)
                        }
                        {$_ -eq "NewDomainName" -and $This.Command.Slot -eq 2}
                        {
                            $This.CheckItem("Child", $xItem)
                        }
                    }

                    $xItem.Control.Visibility = "Visible"
                    $xIcon.Source              = $This.Icon[$xItem.Check]
                    $xIcon.Tooltip             = $xItem.Reason
                    $xIcon.Visibility          = "Visible"
                }
            }
        }
        CheckPassword()
        {
            $Pattern        = $This.Validation.Password()
            $Password       = $This.Get("SafeModeAdministratorPassword")
            $Password.Value = $Password.Control.Password

            $Confirm        = $This.Get("Confirm")
            $Confirm.Value  = $Confirm.Control.Password

            Switch -Regex ($Password.Value)
            {
                Default
                {
                    $This.Validate($Password, "[!] 10 chars: (1+) Upper/Lower/Special/Numeric")
                }
                $Pattern
                {
                    $This.Validate($Password, "[+] Passed")
                }
            }

            Switch ($Password.Check)
            {
                0
                {
                    $This.Validate($Confirm, "[!] Password not valid")
                }
                1
                {
                    If ($Confirm.Value -ne $Password.Value)
                    {
                        $This.Validate($Confirm, "[!] Confirmation error")
                    }
                    ElseIf ($Confirm.Value -eq $Password.Value)
                    {
                        $This.Validate($Confirm, "[+] Passed")
                    }
                }
            }

            ForEach ($xItem in $Password, $Confirm)
            {
                $xIcon         = $This.Xaml.Get(($xItem.Name -Replace "Text$", "Icon"))
                $xIcon.Source  = $This.Icon[$xItem.Check]
                $xIcon.Tooltip = $xItem.Reason
            }
        }
        Browse([String]$Name)
        {
            $Object                  = $This.Get($Name)
            IF (!$Object)
            {
                Throw "Exception [!} Invalid <browse> option"
            }

            $xItem                   = [System.Windows.Forms.FolderBrowserDialog]::New()

            Try
            {
                If ($Object.Value -and [System.IO.Directory]::Exists($Object.Value))
                {
                    $xItem.SelectedPath = $Object.Value
                }

                If ($xItem.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK)
                {
                    $Object.SetValue($xItem.SelectedPath)
                }
            }
            Finally
            {
                $xItem.Dispose()
            }
        }
        Total()
        {
            $This.Summary = @($This.Item | ? State | ? Property -match "(Text|Password)")

            $Grid = $This.Xaml.Get("Summary")
            $Grid.Items.Clear()

            ForEach ($Item in $This.Summary)
            {
                [Void]$Grid.Items.Add($Item)
            }

            $Ready = 0 -notin $This.Summary.Check
            
            ForEach ($Name in "Start", "Test", "Save")
            {
                $This.Xaml.Get($Name).IsEnabled = $Ready
            }
        }
        [Object] ValidationType([String]$Type)
        {
            Return $This.Validation.Output | ? Type -eq $Type | % Value
        }
        [Object] Reserved()
        {
            Return $This.ValidationType("Reserved")
        }
        [Object] Legacy()
        {
            Return $This.ValidationType("Legacy")
        }
        [Object] SecurityDescriptor()
        {
            Return $This.ValidationType("SecurityDescriptor")
        }
        [Object] Output()
        {
            $Out = [PSCustomObject]::New()

            ForEach ($Item in $This.Item | ? State -eq 1)
            {
                $Value = $Item.Value

                If ($Item.DisplayName -in "ReplicationSourceDc", "SiteName")
                {
                    $I = $Item.Control.SelectedIndex

                    if ($I -ge 0)
                    {
                        $Value = [String]$Item.Control.Items[$I]
                    }
                    else
                    {
                        Continue
                    }

                    If ($Item.DisplayName -eq "ReplicationSourceDc" -and $Value -eq "<Any>")
                    {
                        Continue
                    }
                }

                $Out | Add-Member -MemberType NoteProperty -Name $Item.DisplayName -Value $Value
            }

            Return $Out
        }
        [Hashtable] Parameters()
        {
            $Out = @{}

            ForEach ($Property in $This.Output().PSObject.Properties)
            {
                Switch ($Property.Name)
                {
                    {$_ -in "Confirm", "SafeModeAdministratorPassword"}
                    {
                        Continue
                    }

                    {$_ -in "ForestMode", "DomainMode"}
                    {
                        $Value = $Property.Value

                        If ($Value -ge 6)
                        {
                            $Value = "WinThreshold"
                        }
                        Else
                        {
                            $Value = [String][WindowsServerType]$Value
                        }

                        $Out[$Property.Name] = $Value
                    }

                    Default
                    {
                        $Out[$Property.Name] = $Property.Value
                    }
                }
            }

            If ($This.Command.Slot -in 1, 2)
            {
                $Out["DomainType"] = $This.CurrentDomainType().Value
            }

            Return $Out
        }
        [String] SystemRoot()
        {
            Return [Environment]::GetEnvironmentVariable("SystemRoot")
        }
        [Object] ProfileItem([UInt32]$Index, [String]$Slot, [String]$DisplayName, [String]$Name, [Object]$Control)
        {
            Return [ProfileItem]::New($Index, $Slot, $DisplayName, $Name, $Control)
        }
        [Object] ProfileBoxItem([UInt32]$Index, [String]$Slot, [String]$DisplayName, [String]$Name, [Object]$Control)
        {
            Return [ProfileBoxItem]::New($Index, $Slot, $DisplayName, $Name, $Control)
        }
        [String] ToString()
        {
            Return "<FEDCPromo.ProfileController>"
        }
    }
    
    # // ====================================================================
    # // | [FEDCPromo.Controller]: Orchestrates all components of FEDCPromo |
    # // ====================================================================

    Class FEDCPromoController
    {
        [Object]     $Module
        [UInt32]       $Mode
        [Enum]        $Phase = [FEDCPromoPhase]::Initial
        [Bool]      $Staging
        [Bool]         $Test
        [Object]     $System
        [String]    $Caption
        [UInt32]     $Server
        [Object]    $Network
        [Object]    $Feature
        [Object]       $Xaml
        [Object]    $Profile
        [Object]  $Execution
        [Object] $Connection
        [Object] $Credential
        [Object]       $Dsrm
        [Object]    $Console
        FEDCPromoController()
        {
            
        }
        FEDCPromoController([UInt32]$Mode)
        {
            $This.SetMode($Mode)
            $This.Initialize()

            $This.Prime()
            $This.Reload()
        }
        FEDCPromoController([UInt32]$Mode, [string]$Path)
        {
            $Ctrl = $This

            Get-Process ServerManager -EA 0 | Stop-Process -EA 0

            if (![System.IO.File]::Exists($Path) -or [System.IO.Path]::GetExtension($Path) -ine ".bin")
            {
                Throw "Invalid path"
            }

            $Ctrl.SetMode($Mode)
            $Ctrl.Initialize()
            $Ctrl.Prime()

            $Ctrl.Xaml    = $Ctrl.New("Xaml")
            $Ctrl.Profile = $Ctrl.New("Profile")
            $Ctrl.Profile.AssignIcon($Ctrl.Module)
            $Ctrl.Execution = $Ctrl.New("Execution")

            $Ctrl.StageXaml()

            $IO = [InputObjectController]::New()
            $IO.Load($Ctrl, $Path)

            $Ctrl.Initial("Features")
            $Ctrl.Initial("Dsrm")
            $Ctrl.Initial("Credential")

            ForEach ($Item in $Ctrl.Profile.Item | ? State)
            {
                If ($Item.Slot -in "Path", "Name")
                {
                    $Ctrl.Profile.Check($Item.DisplayName)
                }
            }

            $Ctrl.CheckPassword("Dsrm")
            $Ctrl.CheckConfirm("Dsrm")
            $Ctrl.Profile.Total()

            $Ctrl.Xaml.IO.Show()

            For ($I = 0; $I -lt $Ctrl.Xaml.IO.Main.Items.Count; $I++)
            {
                $Ctrl.Xaml.IO.Main.SelectedIndex = $I
                $Ctrl.Xaml.IO.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
                
                Start-Sleep -Seconds 2
            }

            $Ctrl.Test = $False
            $Ctrl.Execute()
        }
        SetMode([UInt32]$Mode)
        {
            $This.Mode = $Mode
        }
        [Void] Initialize()
        {
            $This.Module   = Get-FEModule -Mode $This.Mode
            $This.Console  = $This.Module.Console
        }
        [Void] Update([Int32]$State, [String]$Status)
        {
            $This.Module.Update($State, $Status)
        }
        [Void] Write([Int32]$State, [String]$Status)
        {
            $xMode            = $This.Module.Mode
            
            $This.Module.Mode = 1
            $This.Module.Update($State, $Status)
            $This.Module.Mode = $xMode

            $This.Module.Write($State, $Status)
        }
        [Void] Error([String]$Status)
        {
            $This.Update(-1, $Status)

            $Last = $This.Console.Last().Status
            Throw $Last
        }
        Refresh([String]$Name)
        {
            $Ctrl = $This

            Switch ($Name)
            {
                System
                {
                    $Ctrl.Update(0, "Refreshing [~] FEDCPromo => System")

                    $Ctrl.System   = Get-FESystem -Mode 0 -Level 2
                    $Ctrl.Caption  = $Ctrl.System.OperatingSystem.Caption
                    $Ctrl.Server   = Switch -Regex ($Ctrl.Caption)
                    {
                        "(2000)"        { 0 } "(2003)"        { 1 } "(2008 (?!R2))" { 2 } 
                        "(2008 R2)"     { 3 } "(2012 (?!R2))" { 4 } "(2012 R2)"     { 5 } 
                        "(2016)"        { 6 } "(2019)"        { 7 } "(2022)"        { 8 }
                        "(2025)"        { 9 }
                    }

                    If ($Ctrl.Server -le 3)
                    {
                        $Ctrl.Write(6, "Warning [!] <$($Ctrl.Caption)> may not be supported")
                    }
                }
                Network
                {
                    $Ctrl.Update(0, "Refreshing [~] FEDCPromo => Network")

                    If (!$Ctrl.Network)
                    {
                        $Ctrl.Network = [NetworkControllerMaster]::New(7)   
                    }

                    $Ctrl.Network.Refresh()
                    
                    $Check         = @($Ctrl.Network.Compartment.Output | ? Connected)
                    
                    If ($Check.Count -eq 0)
                    {
                        $Ctrl.Write(1, "Exception [!] No network detected")
                    }
                    Else
                    {
                        $Dhcp = @($Check | ? AddressFamily -eq 4 | ? Dhcp)

                        If ($Dhcp.Count -gt 0)
                        {
                            $Ctrl.Write(6, "Warning [!] Static IP Address not set")
                        }
                    }

                    $Ctrl.LocateDomainControllers()
                }
                Feature
                {
                    $Ctrl.Update(0, "Priming [~] FEDCPromo => Feature")

                    If (!$Ctrl.Feature)
                    {
                        $Ctrl.Feature = [FeatureController]::New()
                    }

                    $Ctrl.Feature.Refresh()

                    If ($Ctrl.System.ComputerSystem.Model -match "Virtual")
                    {
                        $Ctrl.Write(1, "Detected [!] Virtual machine, disabling Veridian features")

                        ForEach ($Item in $Ctrl.Feature.Output | ? Type -eq Veridian)
                        {
                            $Item.Enable  = 0
                            $Item.Install = 0
                        }
                    }
                }
                Connection
                {
                    $Ctrl.Connection = [ConnectionManager]::New()
                }
                Dsrm
                {
                    $Ctrl.Dsrm       = [CredentialObject]::New("Dsrm")
                }
                Credential
                {
                    $Ctrl.Credential = [CredentialObject]::New("Credential")
                }
            }
        }
        Prime()
        {
            $Ctrl = $This

            $Ctrl.Refresh("Dsrm")
            $Ctrl.Refresh("Credential")
            $Ctrl.Refresh("Connection")
            $Ctrl.Refresh("System")
            $Ctrl.Refresh("Network")
            $Ctrl.Refresh("Feature")
        }
        Reload()
        {
            $Ctrl = $This

            $Ctrl.Update(0, "Staging [~] [FightingEntropy(π)]://Domain Controller Provisioning")

            If ($This.Xaml)
            {
                Try { $This.Xaml.IO.Close() } Catch { $This.Update(-1, "Exception [!] Closing Xaml") }
            }

            $Ctrl.Xaml       = $Ctrl.New("Xaml")
            $Ctrl.Profile    = $Ctrl.New("Profile")
            $Ctrl.Profile.AssignIcon($Ctrl.Module)

            $Ctrl.Execution  = $Ctrl.New("Execution")

            $Ctrl.StageXaml()

            $Ctrl.Update(0,"Staged [+] [FightingEntropy(π)]://Domain Controller Provisioning")

            $Ctrl.Xaml.Invoke()
        }
        [String] Label([String]$Status)
        {
            Return "[~] [FightingEntropy($([Char]960))] $Status"
        }
        DumpConsole()
        {
            $This.Console.Finalize()
            $Path = $This.ProgramData()

            ForEach ($Item in "Secure Digits Plus LLC", "Logs")
            {
                $Path = $Path, $Item -join "\"
                If (!$This.TestPath($Path))
                {
                    [System.IO.Directory]::CreateDirectory($Path) | Out-Null
                }
            }
            
            $FileName = "{0}\{1}-{2}.log" -f $Path, 
                                             $This.Console.End.Time.ToString("yyyy-MMdd-HHmmss"), 
                                             $This.MachineName()

            $This.Update(100,"[+] Console dumped: [$FileName]")

            $Value    = $This.Console.Output | % ToString
            [System.IO.File]::WriteAllLines($FileName,$Value)
        }
        [Object] New([String]$Name)
        {
            $Item = Switch ($Name)
            {
                Module     { Get-FEModule -Mode 1                 }
                System     { Get-FESystem -Mode 0 -Level 2        }
                Network    { [NetworkControllerMaster]::New(7)    }
                Feature    { [FeatureController]::New()           }
                Xaml       { [XamlWindow][FEDCPromoXaml]::Content }
                Profile    { [ProfileController]::New($This.Xaml) }
                Execution  { [ExecutionController]::New()         }
            }

            Switch ([UInt32]!!$Item)
            {
                0 { $This.Update(-1, "Exception [!] Component => $Name") }
                1 { $This.Update( 1, "Created [+] Component => $Name") }
            }

            Return $Item
        }
        [String] ProgramData()
        {
            Return [Environment]::GetEnvironmentVariable("ProgramData")
        }
        [String] MachineName()
        {
            Return [Environment]::MachineName
        }
        [String] SystemRoot()
        {
            Return [Environment]::GetEnvironmentVariable("SystemRoot")
        }
        [UInt32] TestPath([String]$Path)
        {
            Return [System.IO.Directory]::Exists($Path)
        }
        [String] OutputFolder()
        {
            return $This.ProgramData(), "Secure Digits Plus LLC", "FEDCPromo" -join "\"
        }
        [String] InsertLine([String]$Char)
        {
            Return "$($Char[0])" | % { $_.PadRight(80, $_) }
        }
        SetServer([UInt32]$Index)
        {
            $This.Profile.SetServer($Index)
        }
        SetForestMode([UInt32]$Index)
        {
            $This.Profile.SetForestMode($Index)
        }
        SetDomainMode([UInt32]$Index)
        {
            $This.Profile.SetDomainMode($Index)
        }
        SetDomainType([UInt32]$Index)
        {
            $This.Profile.SetDomainType($Index)
        }
        SetProfile([UInt32]$Index)
        {
            $Ctrl = $This

            $Ctrl.Profile.SetProfile($Index)
            $Ctrl.Initial("Dsrm")
            $Ctrl.Initial("Credential")
            $Ctrl.Profile.Total()
        }
        ToggleStaging()
        {
            $This.Profile.ToggleStaging()
        }
        Total()
        {
            $This.Execution.Clear("Summary")
            
            ForEach ($Item in $This.Profile.Item | ? State | ? Property -match "(Text|Password)")
            {
                $This.Execution.Summary += $Item
            }

            $This.Reset($This.Xaml.IO.Summary, $This.Execution.Summary)
        }
        [String] Icon([UInt32]$Type)
        {
            Return $This.Profile.Icon[$Type]
        }
        ValidateNetwork()
        {
            $Ctrl     = $This
            $xItem    = $Ctrl.Xaml.IO.SystemNetwork.SelectedItem
            $IPv4     = $Null -ne $xItem -and $xItem.AddressFamily -eq 4
            $Static   = $Ctrl.Xaml.IO.NetworkType.SelectedIndex -eq 0
            $xDhcp    = $Ctrl.Xaml.IO.NetworkType.SelectedIndex -eq 1

            $Ctrl.Xaml.IO.NetworkText.IsEnabled         = $IPv4 -and $Static
            $Ctrl.Xaml.IO.NetworkGatewayText.IsEnabled  = $IPv4 -and $Static
            $Ctrl.Xaml.IO.NetworkDnsText.IsEnabled      = $IPv4
            $Ctrl.Xaml.IO.NetworkType.IsEnabled         = $IPv4
            $Ctrl.Xaml.IO.NetworkAssign.IsEnabled       = $False

            If (!$IPv4)
            {
                $Ctrl.Xaml.IO.NetworkIcon.Source        = $Null
                $Ctrl.Xaml.IO.NetworkGatewayIcon.Source = $Null
                $Ctrl.Xaml.IO.NetworkDnsIcon.Source     = $Null
                
                Return
            }

            $xNetwork = $Ctrl.Xaml.IO.NetworkText.Text.Trim()
            $xGateway = $Ctrl.Xaml.IO.NetworkGatewayText.Text.Trim()
            $xDns     = $Ctrl.Xaml.IO.NetworkDnsText.Text.Trim()

            # // Valid
            $V        = @{ 

                NW    = $Ctrl.Profile.Validation.Network($xNetwork)
                GW    = $Ctrl.Profile.Validation.IPv4($xGateway)
                Dns   = $Ctrl.Profile.Validation.Dns($xDns)
            }

            # // Diff
            $D        = @{

                NW    = $xNetwork -ne $xItem.Loadout.Network
                GW    = $xGateway -ne $xItem.Loadout.Gateway
                Dns   = $xDns     -ne $xItem.Loadout.Dns
                Dhcp  = $Ctrl.Xaml.IO.NetworkType.SelectedINdex -ne [Int32]$xItem.Dhcp
            }

            $Changed  = $D.Nw -or $D.GW -or $D.Dns -or $D.Dhcp

            if ($Static)
            {
                $Ctrl.Xaml.IO.NetworkAssign.IsEnabled   = $Changed -and $V.NW -and $V.GW -and $V.Dns
            }
            ElseIf ($xDhcp)
            {
                $Ctrl.Xaml.IO.NetworkAssign.IsEnabled   = $Changed -and $V.Dns
            }

            If ($Static)
            {
                $Ctrl.Xaml.IO.NetworkIcon.Source        = $Ctrl.Icon([UInt32]$V.NW)
                $Ctrl.Xaml.IO.NetworkGatewayIcon.Source = $Ctrl.Icon([UInt32]$V.GW)
            }
            Else
            {
                $Ctrl.Xaml.IO.NetworkIcon.Source        = $Null
                $Ctrl.Xaml.IO.NetworkGatewayIcon.Source = $Null
            }

            $Ctrl.Xaml.IO.NetworkDnsIcon.Source         = $Ctrl.Icon([UInt32]$V.Dns)
        }
        Validate_Name([String]$Name)
        {
            $Item       = $This.Profile.Get($Name)

            $Item.Value = $Item.Control.Text

            If ($Item.State -eq 1)
            {
                $This.Profile.Check($Name)
                $This.Profile.Total()
            }
        }
        GotFocus_Name([String]$Name)
        {
            $Item = $This.Profile.Get($Name)

            If ($Item -and $Item.State -eq 1)
            {
                If ($Item.Control.Text -eq $This.Profile.DefaultText($Name))
                {
                    $Item.SetValue("")
                }
            }
        }
        LostFocus_Name([String]$Name)
        {
            $Item = $This.Profile.Get($Name)

            If ($Item -and $Item.State -eq 1)
            {
                If ($Item.Control.Text -eq "")
                {
                    $Item.SetValue($This.Profile.DefaultText($Name))
                }
            }
        }
        CheckPassword([string]$Type)
        {
            Switch ($Type)
            {
                Dsrm
                {
                    $Pass         = $This.Profile.Get("SafeModeAdministratorPassword")
                    $Pass.Value   = $Pass.Control.Password

                    $Pass.Check   = [UInt32]($Pass.Value -match $This.Profile.Validation.Password())
                    $Pass.Reason  = @("[!] 10 chars: (1+) Upper/Lower/Special/Numeric","[+] Passed")[[Int32]$Pass.Check]

                    $Icon         = $This.Xaml.IO.DsrmPasswordIcon
                    $Icon.Source  = $This.Icon($Pass.Check)
                    $Icon.Tooltip = $Pass.Reason
                }
                Credential
                {
                    $Pass         = $This.Xaml.IO.ConnectionPasswordText
                    $Valid        = [UInt32]($Pass.Password.Length -gt 0)

                    $Reason       = @("[!] Password required", "[+] Passed")[[Int32]$Valid]

                    $Icon         = $This.Xaml.IO.ConnectionPasswordIcon
                    $Icon.Source  = $This.Icon($Valid)
                    $Icon.Tooltip = $Reason
                }
            }
        }
        CheckConfirm([string]$Type)
        {
            Switch ($Type)
            {
                Dsrm
                {
                    $Pass         = $This.Profile.Get("SafeModeAdministratorPassword")
                    $Pass.Value   = $Pass.Control.Password

                    $Conf         = $This.Profile.Get("Confirm")
                    $Conf.Value   = $Conf.Control.Password

                    $Pw           = $Pass.Check -eq 1
                    $Co           = $Conf.Value.Length -gt 0
                    $Mx           = $Pass.Control.Password -ceq $Conf.Control.Password

                    $Conf.Check   = [UInt32]($Pw -and $Co -and $Mx)
                    $Conf.Reason  = @("[!] Confirmation mismatch","[+] Passed")[[Int32]$Conf.Check]

                    $Icon         = $This.Xaml.IO.DsrmConfirmIcon
                    $Icon.Source  = $This.Icon($Conf.Check)
                    $Icon.Tooltip = $Conf.Reason
                }
                Credential
                {
                    $Pass         = $This.Xaml.IO.ConnectionPasswordText
                    $Conf         = $This.Xaml.IO.ConnectionConfirmText

                    $Pw           = $Pass.Password.Length -gt 0
                    $Mx           = $Pass.Password -ceq $Conf.Password

                    $Valid        = [UInt32]($Pw -and $Mx)

                    $Reason       = @("[!] Confirmation mismatch","[+] Passed")[[Int32]$Valid]

                    $Icon         = $This.Xaml.IO.ConnectionConfirmIcon
                    $Icon.Source  = $This.Icon($Valid)
                    $Icon.Tooltip = $Reason
                }
            }
        }
        CheckAssign([String]$Type)
        {
            Switch ($Type)
            {
                Dsrm
                {
                    $Pass    = $This.Profile.Get("SafeModeAdministratorPassword")
                    $Conf    = $This.Profile.Get("Confirm")
                    $Valid   = $Pass.Check -eq 1 -and $Conf.Check -eq 1
                    $Changed = $True

                    If ($This.Dsrm.Object)
                    {
                        $Changed = $Pass.Control.Password -cne $This.Dsrm.Object.Password
                    }

                    $This.Xaml.IO.DsrmAssign.IsEnabled = $Valid -and $Changed
                }
                Credential
                {
                    $User    = $This.Xaml.IO.ConnectionUsernameText.Text.Trim()
                    $Pass    = $This.Xaml.IO.ConnectionPasswordText.Password
                    $Conf    = $This.Xaml.IO.ConnectionConfirmText.Password
                    $Mx      = $Pass -ceq $Conf
                    $Px      = $Pass.Length -gt 0
                    $Valid   = !!$User -and $Mx -and $Px
                    $Changed = $True

                    If ($This.Credential.Object)
                    {
                        $Changed = $User -cne $This.Credential.Username -or $Pass -cne $This.Credential.Object.Password
                    }

                    $This.Xaml.IO.ConnectionAssign.IsEnabled = $Valid -and $Changed
                }
            }
        }
        Reset([Object]$xSender, [Object]$Object)
        {
            $xSender.Items.Clear()

            ForEach ($Item in $Object)
            {
                [Void]$xSender.Items.Add($Item)
            }
        }
        Stage([string]$Name)
        {
            $Ctrl = $This

            # $Ctrl.Update(0, "Staging [~] $Name") | Out-Null

            Switch ($Name)
            {
                Command
                {
                    $Ctrl.Xaml.IO.CommandSlot.Add_SelectionChanged(
                    {
                        $Index = $Ctrl.Xaml.IO.CommandSlot.SelectedIndex

                        If ($Index -ge 0 -and !$Ctrl.Profile.Staging)
                        {
                            $Ctrl.SetProfile($Index)
                        }
                    })
                }
                System
                {
                    $Ctrl.Xaml.IO.SystemNameText.Add_TextChanged(
                    {
                        $Name   = $Ctrl.Xaml.IO.SystemNameText.Text.Trim()
                        $Icon   = $Ctrl.Xaml.IO.SystemNameIcon
                        $Button = $Ctrl.Xaml.IO.SystemNameAssign

                        If ($Name -eq $Env:ComputerName)
                        {
                            $Icon.Source      = $Null
                            $Icon.ToolTip     = $Null
                            $Button.IsEnabled = $False
                        }
                        Else
                        {
                            $Valid            = $Ctrl.Profile.Validation.Hostname($Name)

                            $Icon.Source      = $Ctrl.Icon($Valid)
                            $Icon.ToolTip     = @("[!] Invalid hostname", "[+] Valid hostname")[$Valid]

                            $Button.IsEnabled = $Valid
                        }
                    })

                    $Ctrl.Xaml.IO.SystemNameAssign.Add_Click(
                    {
                        $Name    = $Ctrl.Xaml.IO.SystemNameText.Text.Trim()

                        If ($Ctrl.Profile.Validation.Hostname($Name) -and $Name -ne $Env:ComputerName)
                        {
                            $Caption = "Rename Computer?"
                            $Message = "Are you sure you want to change the name of the system to: `n$Name"

                            $Select  = [System.Windows.MessageBox]::Show($Message, $Caption, [System.Windows.MessageBoxButton]::YesNo)

                            If ($Select -eq "Yes")
                            {
                                Try
                                {
                                    Rename-Computer -NewName $Name -Force -EA 1

                                    $Ctrl.Update(1, "Renamed [+] Computer => $Name, restarting...")

                                    Restart-Computer -EA 1
                                }
                                Catch
                                {
                                    $Ctrl.Update(-1, "Exception [!] Renaming computer => $($_.Exception.Message)")
                                }
                            }
                        }
                    })

                    $Ctrl.Xaml.IO.SystemNetwork.Add_SelectionChanged(
                    {
                        $Index = $Ctrl.Xaml.IO.SystemNetwork.SelectedIndex

                        If ($Index -ge 0)
                        {
                            $Item = $Ctrl.Xaml.IO.SystemNetwork.SelectedItem

                            $Ctrl.Xaml.IO.NetworkText.Text          = $Item.Loadout.Network
                            $Ctrl.Xaml.IO.NetworkGatewayText.Text   = $Item.Loadout.Gateway
                            $Ctrl.Xaml.IO.NetworkDnsText.Text       = $Item.Loadout.Dns
                            $Ctrl.Xaml.IO.NetworkType.SelectedIndex = $Item.Dhcp
                            $Ctrl.Xaml.IO.NetworkAssign.IsEnabled   = $False
                        }
                        Else
                        {
                            $Ctrl.Xaml.IO.NetworkText.Text          = ""
                            $Ctrl.Xaml.IO.NetworkGatewayText.Text   = ""
                            $Ctrl.Xaml.IO.NetworkDnsText.Text       = ""
                            $Ctrl.Xaml.IO.NetworkType.SelectedIndex = 2

                            $Ctrl.Xaml.IO.NetworkIcon.Source        = $Null
                            $Ctrl.Xaml.IO.NetworkGatewayIcon.Source = $Null
                            $Ctrl.Xaml.IO.NetworkDnsIcon.Source     = $Null

                            $Ctrl.Xaml.IO.NetworkAssign.IsEnabled   = $False
                        }

                        $Ctrl.ValidateNetwork()
                    })

                    $Ctrl.Xaml.IO.NetworkText.Add_TextChanged(
                    {
                        $Ctrl.ValidateNetwork()
                    })

                    $Ctrl.Xaml.IO.NetworkGatewayText.Add_TextChanged(
                    {
                        $Ctrl.ValidateNetwork()
                    })

                    $Ctrl.Xaml.IO.NetworkDnsText.Add_TextChanged(
                    {
                        $Ctrl.ValidateNetwork()
                    })

                    $Ctrl.Xaml.IO.NetworkType.Add_SelectionChanged(
                    {
                        $Ctrl.ValidateNetwork()
                    })

                    $Ctrl.Xaml.IO.NetworkAssign.Add_Click(
                    {

                    })

                    $Ctrl.Xaml.IO.NetworkRefresh.Add_Click(
                    {
                        $Ctrl.Xaml.IO.SystemNetwork.SelectedIndex = -1

                        $Ctrl.Network.Refresh()

                        $Ctrl.Reset($Ctrl.Xaml.IO.SystemNetwork, $Ctrl.Network.Compartment.Output)
                    })
                }
                Features
                {
                    $Ctrl.Xaml.IO.FeatureRefresh.Add_Click(
                    {
                        $Ctrl.Feature.Refresh()

                        $Ctrl.Reset($Ctrl.Xaml.IO.FeatureList, $Ctrl.Feature.Output)
                    })
                }
                Mode
                {
                    $Ctrl.Xaml.IO.ModeForest.Add_SelectionChanged(
                    {
                        $Index = $Ctrl.Xaml.IO.ModeForest.SelectedIndex

                        If ($Index -ge 0 -and !$Ctrl.Profile.Staging)
                        {
                            $Ctrl.SetForestMode($Index)

                            $Ctrl.Reset($Ctrl.Xaml.IO.ModeForestExtension, $Ctrl.Profile.Current("ForestMode"))

                            $Item        = $Ctrl.Profile.Get("ForestMode")
                            $Item.Check  = 1
                            $Item.Reason = "[+] Passed"
                        }
                    })

                    $Ctrl.Xaml.IO.ModeDomain.Add_SelectionChanged(
                    {
                        $Index = $Ctrl.Xaml.IO.ModeDomain.SelectedIndex

                        If ($Index -ge 0 -and !$Ctrl.Profile.Staging)
                        {
                            $Ctrl.SetDomainMode($Index)

                            $Ctrl.Reset($Ctrl.Xaml.IO.ModeDomainExtension, $Ctrl.Profile.Current("DomainMode"))

                            $Item        = $Ctrl.Profile.Get("DomainMode")
                            $Item.Check  = 1
                            $Item.Reason = "[+] Passed"
                        }
                    })
                }
                Dsrm
                {
                    $Ctrl.Xaml.IO.DsrmClear.Add_Click(
                    {
                        $Ctrl.Dsrm.Clear()

                        $Ctrl.Xaml.IO.DsrmPasswordText.Clear()
                        $Ctrl.Xaml.IO.DsrmConfirmText.Clear()

                        ForEach ($Name in "SafeModeAdministratorPassword", "Confirm")
                        {
                            $Item = $Ctrl.Profile.Get($Name)

                            $Item.Value = $Null
                            $Item.Check = 0
                            $Item.Reason = "[!] Unset"
                        }

                        $Ctrl.Xaml.IO.DsrmPasswordIcon.Source  = $Null
                        $Ctrl.Xaml.IO.DsrmPasswordIcon.ToolTip = $Null

                        $Ctrl.Xaml.IO.DsrmConfirmIcon.Source   = $Null
                        $Ctrl.Xaml.IO.DsrmConfirmIcon.ToolTip  = $Null

                        $Ctrl.Initial("Dsrm")
                        $Ctrl.Total()
                    })

                    $Ctrl.Xaml.IO.DsrmPasswordText.Add_PasswordChanged(
                    {
                        $Ctrl.CheckPassword("Dsrm")
                        $Ctrl.CheckAssign("Dsrm")
                        $Ctrl.Total()
                    })

                    $Ctrl.Xaml.IO.DsrmConfirmText.Add_PasswordChanged(
                    {
                        $Ctrl.CheckConfirm("Dsrm")
                        $Ctrl.CheckAssign("Dsrm")
                        $Ctrl.Total()
                    })

                    $Ctrl.Xaml.IO.DsrmAssign.Add_Click(
                    {
                        $Pass = $Ctrl.Profile.Get("SafeModeAdministratorPassword")
                        $Conf = $Ctrl.Profile.Get("Confirm")

                        If ($Pass.Check -eq 1 -and $Conf.Check -eq 1)
                        {
                            $Ctrl.Dsrm.Assign("Administrator", $Ctrl.Xaml.IO.DsrmPasswordText.SecurePassword)

                            $Ctrl.Initial("Dsrm")
                            $Ctrl.CheckAssign("Dsrm")
                            $Ctrl.Total()
                        }
                    })
                }
                Credential
                {
                    $Ctrl.Xaml.IO.ConnectionClear.Add_Click(
                    {
                        $Ctrl.Credential.Clear()

                        $Item = $Ctrl.Connection.Current()

                        If ($Item)
                        {
                            $Item.Credential = $Null
                        }

                        $Ctrl.Xaml.IO.ConnectionUsernameText.Clear()
                        $Ctrl.Xaml.IO.ConnectionPasswordText.Clear()
                        $Ctrl.Xaml.IO.ConnectionConfirmText.Clear()

                        $Ctrl.Initial("Credential")
                    })

                    $Ctrl.Xaml.IO.ConnectionUsernameText.Add_TextChanged(
                    {
                        $Ctrl.CheckAssign("Credential")
                    })

                    $Ctrl.Xaml.IO.ConnectionPasswordText.Add_PasswordChanged(
                    {
                        $Ctrl.CheckPassword("Credential")
                        $Ctrl.CheckAssign("Credential")
                    })

                    $Ctrl.Xaml.IO.ConnectionConfirmText.Add_PasswordChanged(
                    {
                        $Ctrl.CheckConfirm("Credential")
                        $Ctrl.CheckAssign("Credential")
                    })

                    $Ctrl.Xaml.IO.ConnectionAssign.Add_Click(
                    {
                        $User = $Ctrl.Xaml.IO.ConnectionUsernameText.Text.Trim()
                        $Pass = $Ctrl.Xaml.IO.ConnectionPasswordText.Password
                        $Conf = $Ctrl.Xaml.IO.ConnectionConfirmText.Password

                        If ($User -and $Pass -and $Pass -ceq $Conf)
                        {
                            $Ctrl.Credential.Assign($User, $Pass)
                            $Ctrl.Initial("Credential")
                            $Ctrl.CheckAssign("Credential")
                        }
                    })
                }
                Roles
                {
                    $Ctrl.Xaml.IO.RoleInstallDns.Add_IsEnabledChanged(
                    {
                        $Ctrl.Profile.Toggle("InstallDns")
                    })

                    $Ctrl.Xaml.IO.RoleCreateDnsDelegation.Add_IsEnabledChanged(
                    {
                        $Ctrl.Profile.Toggle("CreateDnsDelegation")
                    })

                    $Ctrl.Xaml.IO.RoleNoGlobalCatalog.Add_IsEnabledChanged(
                    {
                        $Ctrl.Profile.Toggle("NoGlobalCatalog")
                    })

                    $Ctrl.Xaml.IO.RoleCriticalReplicationOnly.Add_IsEnabledChanged(
                    {
                        $Ctrl.Profile.Toggle("CriticalReplicationOnly")
                    })

                    $Ctrl.Xaml.IO.PathDatabaseText.Add_TextChanged(
                    {
                        $Ctrl.Profile.Check("DatabasePath")
                    })

                    $Ctrl.Xaml.IO.PathDatabaseBrowse.Add_Click(
                    {
                        $Ctrl.Profile.Browse("DatabasePath")
                    })

                    $Ctrl.Xaml.IO.PathSysvolText.Add_TextChanged(
                    {
                        $Ctrl.Profile.Check("SysvolPath")
                    })

                    $Ctrl.Xaml.IO.PathSysvolBrowse.Add_Click(
                    {
                        $Ctrl.Profile.Browse("SysvolPath")
                    })

                    $Ctrl.Xaml.IO.PathLogText.Add_TextChanged(
                    {
                        $Ctrl.Profile.Check("LogPath")
                    })

                    $Ctrl.Xaml.IO.PathLogBrowse.Add_Click(
                    {
                        $Ctrl.Profile.Browse("LogPath")
                    })
                }
                Names
                {
                    $Ctrl.Xaml.IO.NameParentDomainText.Add_TextChanged(
                    {
                        $Ctrl.Validate_Name("ParentDomainName")
                    })

                    $Ctrl.Xaml.IO.NameParentDomainText.Add_GotFocus(
                    {
                        $Ctrl.GotFocus_Name("ParentDomainName")
                    })

                    $Ctrl.Xaml.IO.NameParentDomainText.Add_LostFocus(
                    {
                        $Ctrl.LostFocus_Name("ParentDomainName")
                    })

                    $Ctrl.Xaml.IO.NameDomainText.Add_TextChanged(
                    {
                        $Ctrl.Validate_Name("DomainName")
                    })

                    $Ctrl.Xaml.IO.NameDomainText.Add_GotFocus(
                    {
                        $Ctrl.GotFocus_Name("DomainName")
                    })

                    $Ctrl.Xaml.IO.NameDomainText.Add_LostFocus(
                    {
                        $Ctrl.LostFocus_Name("DomainName")
                    })

                    $Ctrl.Xaml.IO.NameNewDomainText.Add_TextChanged(
                    {
                        $Ctrl.Validate_Name("NewDomainName")
                    })

                    $Ctrl.Xaml.IO.NameNewDomainText.Add_GotFocus(
                    {
                        $Ctrl.GotFocus_Name("NewDomainName")
                    })

                    $Ctrl.Xaml.IO.NameNewDomainText.Add_LostFocus(
                    {
                        $Ctrl.LostFocus_Name("NewDomainName")
                    })

                    $Ctrl.Xaml.IO.NameDomainNetBiosText.Add_TextChanged(
                    {
                        $Ctrl.Validate_Name("DomainNetBiosName")
                    })

                    $Ctrl.Xaml.IO.NameDomainNetBiosText.Add_GotFocus(
                    {
                        $Ctrl.GotFocus_Name("DomainNetBiosName")
                    })

                    $Ctrl.Xaml.IO.NameDomainNetBiosText.Add_LostFocus(
                    {
                        $Ctrl.LostFocus_Name("DomainNetBiosName")
                    })

                    $Ctrl.Xaml.IO.NameNewDomainNetBiosText.Add_TextChanged(
                    {
                        $Ctrl.Validate_Name("NewDomainNetBiosName")
                    })

                    $Ctrl.Xaml.IO.NameNewDomainNetBiosText.Add_GotFocus(
                    {
                        $Ctrl.GotFocus_Name("NewDomainNetBiosName")
                    })

                    $Ctrl.Xaml.IO.NameNewDomainNetBiosText.Add_LostFocus(
                    {
                        $Ctrl.LostFocus_Name("NewDomainNetBiosName")
                    })
                }
                Connection
                {
                    $Ctrl.Xaml.IO.ConnectionList.Add_SelectionChanged(
                    {
                        If (!$Ctrl.Profile.Staging)
                        {
                            $Index = $Ctrl.Xaml.IO.ConnectionList.SelectedIndex

                            If ($Index -ge 0)
                            {
                                $Ctrl.Connection.Select($Index)
                                $Ctrl.Initial("Connection")
                            }
                        }
                    })

                    $Ctrl.Xaml.IO.ConnectionRefresh.Add_Click(
                    {
                        $Ctrl.RefreshDomainControllers()
                    })

                    $Ctrl.Xaml.IO.ConnectionPort.Add_TextChanged(
                    {
                        $Port = 0

                        If ([UInt32]::TryParse($Ctrl.Xaml.IO.ConnectionPort.Text, [ref]$Port))
                        {
                            If ($Port -ge 1 -and $Port -le 65535)
                            {
                                $Ctrl.Connection.SetPort($Port)
                            }
                        }
                    })

                    $Ctrl.Xaml.IO.ConnectionConnect.Add_Click(
                    {
                        $Ctrl.Connect()
                    })

                    $Ctrl.Xaml.IO.ModeReplicationSourceDc.Add_SelectionChanged(
                    {
                        If ($Ctrl.Xaml.IO.ModeReplicationSourceDc.SelectedIndex -ge 0 -and !$Ctrl.Profile.Staging)
                        {
                            $Item        = $Ctrl.Profile.Get("ReplicationSourceDc")
                            $Item.Value  = $Item.GetValue()

                            $Item.Check  = 1
                            $Item.Reason = "[+] Passed"

                            $Ctrl.Total()
                        }
                    })

                    $Ctrl.Xaml.IO.ModeSiteName.Add_SelectionChanged(
                    {
                        If ($Ctrl.Xaml.IO.ModeSiteName.SelectedIndex -ge 0 -and !$Ctrl.Profile.Staging)
                        {
                            $Item        = $Ctrl.Profile.Get("SiteName")
                            $Item.Value  = $Item.GetValue()

                            $Item.Check  = 1
                            $Item.Reason = "[+] Passed"

                            $Ctrl.Total()
                        }
                    })
                }
                Summary
                {

                }
                Control
                {
                    $Ctrl.Xaml.IO.Start.Add_Click(
                    {
                        $Ctrl.Start()
                    })

                    $Ctrl.Xaml.IO.Test.Add_Click(
                    {
                        $Ctrl.Test()
                    })

                    $Ctrl.Xaml.IO.Save.Add_Click(
                    {
                        $Ctrl.Save()
                    })

                    $Ctrl.Xaml.IO.Load.Add_Click(
                    {
                        $Ctrl.Load()
                    })
                }
            }
        }
        Initial([string]$Name)
        {
            $Ctrl = $This

            # $Ctrl.Update(0, "Initial [~] $Name")

            Switch ($Name)
            {
                Command
                {
                    $Ctrl.Reset($Ctrl.Xaml.IO.CommandSlot, $Ctrl.Profile.Command.Command.Output.Type)

                    $Ctrl.SetProfile($Ctrl.Profile.Command.Slot)
                }
                System
                {
                    $Ctrl.Reset($Ctrl.Xaml.IO.SystemCaption, $Ctrl.System.OperatingSystem)
                    $Ctrl.Reset($Ctrl.Xaml.IO.SystemExtension, $Ctrl.System.OperatingSystem)

                    $Ctrl.Xaml.IO.SystemNameText.Text = $Env:ComputerName
                    
                    $Ctrl.Reset($Ctrl.Xaml.IO.SystemNetwork, $Ctrl.Network.Compartment.Output)
                }
                Features
                {
                    $Ctrl.Reset($Ctrl.Xaml.IO.FeatureList, $Ctrl.Feature.Output)
                }
                Mode
                {
                    $Ctrl.Reset($Ctrl.Xaml.IO.ModeForest, $Ctrl.Profile.Command.ForestMode.Output)
                    $Ctrl.Reset($Ctrl.Xaml.IO.ModeDomain, $Ctrl.Profile.Command.DomainMode.Output)

                    $Ctrl.SetServer($Ctrl.Server)
                }
                Dsrm
                {
                    $Object   = $Ctrl.Dsrm.Object
                    $Assigned = $Null -ne $Object

                    If ($Assigned)
                    {
                        $Password = $Object.Password

                        $Ctrl.Xaml.IO.DsrmPasswordText.Password = $Password
                        $Ctrl.Xaml.IO.DsrmConfirmText.Password  = $Password
                    }

                    $Ctrl.Xaml.IO.DsrmPasswordText.IsEnabled    = !$Assigned
                    $Ctrl.Xaml.IO.DsrmConfirmText.IsEnabled     = !$Assigned

                    $Ctrl.Xaml.IO.DsrmAssign.IsEnabled          = $False
                    $Ctrl.Xaml.IO.DsrmClear.IsEnabled           = $Assigned
                }
                Credential
                {
                    $Object   = $Ctrl.Credential.Object
                    $Assigned = $Null -ne $Object

                    If ($Assigned)
                    {
                        $Ctrl.Xaml.IO.ConnectionUsernameText.Text     = $Object.Username
                        $Ctrl.Xaml.IO.ConnectionPasswordText.Password = $Object.Password
                        $Ctrl.Xaml.IO.ConnectionConfirmText.Password  = $Object.Password
                    }

                    $Ctrl.Xaml.IO.ConnectionUsernameText.IsEnabled    = !$Assigned
                    $Ctrl.Xaml.IO.ConnectionPasswordText.IsEnabled    = !$Assigned
                    $Ctrl.Xaml.IO.ConnectionConfirmText.IsEnabled     = !$Assigned

                    $Ctrl.Xaml.IO.ConnectionAssign.IsEnabled          = $False
                    $Ctrl.Xaml.IO.ConnectionClear.IsEnabled           = $Assigned
                }
                Roles
                {
                    $Ctrl.Reset($Ctrl.Xaml.IO.ModeReplicationSourceDc, $Null)
                    $Ctrl.Reset($Ctrl.Xaml.IO.ModeSiteName, $Null)
                }
                Names
                {

                }
                Connection
                {
                    $Ctrl.Profile.ToggleStaging()

                    Try
                    {
                        $Item = $Ctrl.Connection.Current()

                        $Ctrl.Reset($Ctrl.Xaml.IO.ConnectionList, $Ctrl.Connection.Dc)

                        If ($Item)
                        {
                            $Ctrl.Xaml.IO.ConnectionList.SelectedIndex = $Ctrl.Connection.Selected
                            $Ctrl.Xaml.IO.ConnectionAddress.Text       = @($Item.IpAddress;$Item.DnsName)[!!$Item.DnsName]

                            If ($Item.Connected)
                            {
                                $Ctrl.Profile.AssignConnection($Item)

                                $Slot = $Ctrl.Profile.Command.Slot
                                $Prop = @("DomainName","ParentDomainName")[[UInt32]$Slot -in 1, 2]

                                If ($Slot -ne 0)
                                {
                                    $Ctrl.Profile.Get($Prop).SetValue($Item.Domain)
                                }

                                $Ctrl.Reset($Ctrl.Xaml.IO.ModeSiteName, $Item.Sitename)

                                $Ctrl.Reset($Ctrl.Xaml.IO.ModeReplicationSourceDc, @($Item.ReplicationDc) + @("<Any>"))

                                $Ctrl.Xaml.IO.ModeSiteName.SelectedItem = $Item.Site
                                $Ctrl.Xaml.IO.ModeReplicationSourceDc.SelectedIndex = 0
                            }
                        }
                        Else
                        {
                            $Ctrl.Xaml.IO.ConnectionList.SelectedIndex = -1
                            $Ctrl.Xaml.IO.ConnectionAddress.Clear()
                        }
                    }
                    Finally
                    {
                        $Ctrl.Profile.ToggleStaging()
                    }
                }
                Summary
                {
                    $Ctrl.Reset($Ctrl.Xaml.IO.Summary, $Ctrl.Execution.Summary)

                    $Ctrl.Xaml.IO.Start.IsEnabled = 0 -notin $Ctrl.Execution.Summary.Check
                    $Ctrl.Xaml.IO.Test.IsEnabled  = 0 -notin $Ctrl.Execution.Summary.Check
                    $Ctrl.Xaml.IO.Save.IsEnabled  = 0 -notin $Ctrl.Execution.Summary.Check
                }
                Control
                {
                    $Ctrl.Profile.Total()
                    $Ctrl.Xaml.IO.Load.IsEnabled = $true
                }
            }
        }
        StageXaml()
        {
            $Ctrl          = $This

            $Ctrl.Stage("Command")
            $Ctrl.Stage("System")
            $Ctrl.Stage("Features")
            $Ctrl.Stage("Mode")
            $Ctrl.Stage("Dsrm")
            $Ctrl.Stage("Credential")
            $Ctrl.Stage("Roles")
            $Ctrl.Stage("Names")
            $Ctrl.Stage("Connection")
            $Ctrl.Stage("Summary")
            $Ctrl.Stage("Control")

            $Ctrl.Initial("Command")
            $Ctrl.Initial("System")
            $Ctrl.Initial("Features")
            $Ctrl.Initial("Mode")
            $Ctrl.Initial("Dsrm")
            $Ctrl.Initial("Credential")
            $Ctrl.Initial("Roles")
            $Ctrl.Initial("Names")
            $Ctrl.Initial("Connection")
            $Ctrl.Initial("Summary")
            $Ctrl.Initial("Control")
        }
        LocateDomainControllers()
        {
            $This.Connection.Assign($This.Network.GetDomainControllers())
        }
        RefreshDomainControllers()
        {
            $This.Update(0,"[~] Refreshing domain controllers")

            $This.Network.Refresh()

            $This.LocateDomainControllers()

            if ($This.Xaml)
            {
                $This.Initial("Connection")
            }

            $This.Update(1,"[+] Domain controllers found: $($This.Connection.Dc.Count)")
        }
        Connect()
        {
            $This.Update(0, "[~] Connecting to domain controller")

            Try
            {
                $Address = $This.Xaml.IO.ConnectionAddress.Text.Trim()
                $Item    = $This.Connection.Current()

                If ($Address)
                {
                    $Match = $This.Connection.Dc | ? { $_.IpAddress -eq $Address -or $_.DnsName -eq $Address } | Select-Object -First 1

                    If ($Match)
                    {
                        $This.Connection.Select($Match.Index)
                        $Item = $This.Connection.Current()
                    }
                    Else
                    {
                        $Client = [System.Net.Sockets.TcpClient]::New()

                        Try
                        {
                            $Task = $Client.ConnectAsync($Address, [Int32]$This.Connection.Port)

                            If (!$Task.Wait(2000))
                            {
                                Throw "LDAP target is unreachable: $Address"
                            }

                            $Task.GetAwaiter().GetResult()
                        }
                        Finally
                        {
                            $Client.Dispose()
                        }

                        # Only resolve a reachable target.
                        $H         = $This.Network.ResolveHost($Address)
                        $Addresses = @($H.IpAddress, $H.DnsName) | ? { $_ }

                        $Match = $This.Connection.Dc | ? { $_.IpAddress -in $Addresses -or $_.DnsName -in $Addresses } | Select-Object -First 1

                        If ($Match)
                        {
                            $This.Connection.Select($Match.Index)
                            $Item = $This.Connection.Current()
                        }
                        Else
                        {
                            $Item = [ConnectionItem]::New($This.Connection.Dc.Count, "Domain Controller", $H)

                            $This.Connection.Dc += $Item
                            $This.Connection.Select($Item.Index)
                        }
                    }
                }

                If (!$Item)
                {
                    Throw "No domain controller selected"
                }

                If (!$This.Credential.Object)
                {
                    Throw "No credentials assigned"
                }

                $Item.AssignCredential($This.Credential.ToPsCredential())

                $This.Connection.Connect()

                $This.Profile.AssignConnection($Item)

                $This.Initial("Connection")

                $This.Update(1, "[+] Connected to domain controller")
            }
            Catch
            {
                $This.Initial("Connection")

                $This.Update(-1, "Connection failed: $($_.Exception.Message)")
            }
        }
        Test()
        {
            $This.Test = $True
            $This.Execute()
        }
        Start()
        {
            $This.Test = $False
            $This.Execute()
        }
        Save()
        {
            $Folder = $This.OutputFolder()
            $Path   = "$Folder\{0}-{1}.bin" -f $This.Console.Start.Time.ToString("yyyy-MMdd"), $This.System.Snapshot.ComputerName

            if (!$This.TestPath($Folder))
            {
                [System.IO.Directory]::CreateDirectory($Folder) | Out-Null
            }

            $IO     = [InputObjectController]::New()
            $IO.Save($This)
            $IO.Export($Path)
        }
        Load()
        {
            $Dialog                  = New-Object System.Windows.Forms.OpenFileDialog
            $Dialog.InitialDirectory = $This.OutputFolder()
            $Dialog.Filter           = "FEDCPromo configuration (*.bin)|*.bin"
            $Dialog.CheckFileExists  = $True
            $Dialog.Multiselect      = $False

            Switch ($Dialog.ShowDialog())
            {
                OK
                {
                    $IO = [InputObjectController]::New()
                    $IO.Load($This, $Dialog.FileName)

                    # Initialize restored controls
                    $This.Initial("Features")
                    $This.Initial("Dsrm")
                    $This.Initial("Credential")

                    # Validate restored paths and names
                    ForEach ($Item in $This.Profile.Item | ? State)
                    {
                        If ($Item.Slot -in "Path", "Name")
                        {
                            $This.Profile.Check($Item.DisplayName)
                        }
                    }

                    # Validate restored DSRM
                    $This.CheckPassword("Dsrm")
                    $This.CheckConfirm("Dsrm")

                    # Refresh summary and button states
                    $This.Profile.Total()
                }
                Default
                {

                }
            }
        }
        [Object] ScheduledTaskAction()
        {
            $Script    = $This.OutputFolder(), "FEDCPromo-Launcher.ps1" -join "\"
            $Date      = [DateTime]::Now.AddHours(-24)
            $Config    = @(Get-ChildItem $This.OutputFolder() | ? Name -match '^\d{4}-\d{4}-.+\.bin$' | ? LastWriteTime -gt $Date)
            $InputPath = $Null
            
            Switch ($Config.Count)
            {
                0 { Throw "Exception [!] Configuration not found" }
                1 { $InputPath = $Config[0].Fullname              }
                Default
                {
                    $InputPath = $Config | Sort-Object LastWriteTime -Descending | Select-Object -First 1 | % Fullname
                }
            }
            
            $Argument = "-NoProfile -STA -ExecutionPolicy Bypass -File `"$Script`" -Mode 0 -InputPath `"$InputPath`""

            $Splat = @{ 

                Execute          = "PowerShell"
                Argument         = $Argument
                Id               = "FEDCPromo-Dev"
                WorkingDirectory = $This.OutputFolder()
            }

            $Action = New-ScheduledTaskAction @Splat

            If ($Action.Id -ne $Splat.Id)
            {
                $Action.Id = $Splat.Id
            }
            
            Return $Action
        }
        [Object] ScheduledTaskTrigger()
        {
            Return New-ScheduledTaskTrigger -AtLogOn
        }
        [Void] RegisterScheduledTask()
        {
            $Task    = $This.GetScheduledTask()
            $Action  = $This.ScheduledTaskAction()
            $Trigger = $This.ScheduledTaskTrigger()

            If (!$Task)
            {
                $Splat   = @{ 

                    TaskName    = "FEDCPromo"
                    Action      = $Action
                    Trigger     = $Trigger
                    RunLevel    = "Highest"
                    Description = "[FightingEntropy($([char]960))]://Domain Controller Provisioning"
                }

                try
                {
                    Register-ScheduledTask @Splat -EA Stop | Out-Null

                    $This.Update(1, "Registered [+] Task -> FEDCPromo")
                }
                catch
                {
                    $This.Write(1, "Failed [!] Task -> FEDCPromo: $($_.Exception.Message)")
                    Throw
                }
            }
            Else
            {
                $Existing = $Task.Actions | Select-Object -First 1

                $F = @{ 
                    
                    Exe   = $Existing.Execute -ne $Action.Execute 
                    Args  = $Existing.Arguments -ne $Action.Arguments
                    Wd    = $Existing.WorkingDirectory -ne $Action.WorkingDirectory
                    Id    = $Existing.Id -ne $Action.Id
                    Count = @($Task.Triggers | ? { $_.CimClass.CimClassName -eq "MSFT_TaskLogonTrigger"}).Count -eq 0
                }

                $Changed = $F.Exe -or $F.Args -or $F.Wd -or $F.Id -or $F.Count

                If ($Changed)
                {
                    Try
                    {
                        Set-ScheduledTask -TaskName FEDCPromo -Action $Action -Trigger $Trigger -EA Stop | Out-Null

                        $This.Update(0, "Updated [~] Task -> FEDCPromo")
                    }
                    Catch
                    {
                        $This.Write(1, "Failed [!] Task -> FEDCPromo: $($_.Exception.Message)")
                        Throw
                    }
                }
            }
        }
        [Void] UnregisterScheduledTask()
        {
            If ($This.GetScheduledTask())
            {
                Try
                {
                    Unregister-ScheduledTask -TaskName FEDCPromo -Confirm:$False -EA Stop

                    $This.Update(1, "Removed [+] Task -> FEDCPromo")
                }
                Catch
                {
                    $This.Write(1, "Failed [!] Task removal -> FEDCPromo: $($_.Exception.Message)")
                    Throw
                }
            }
        }
        [Object] GetScheduledTask()
        {
            $Task = Get-ScheduledTask -TaskName FEDCPromo -EA SilentlyContinue

            if ($Null -eq $Task)
            {
                return $Null
            }

            return $Task
        }
        [Object] InstallWindowsFeature([String]$Name, [bool]$Test = $true)
        {
            Return Install-WindowsFeature -Name $Name -IncludeAllSubfeature -IncludeManagementTools -WhatIf:$Test
        }
        [Bool] Features()
        {
            $This.Write(0, "Exfiltrating [~] FEDCPromo => Selected features")

            $This.Execution.Clear("Result")

            $Count = $This.Execution.Feature.Count

            If ($Count -eq 0)
            {
                Return $True
            }

            ForEach ($Item in $This.Execution.Feature)
            {
                $Status = "{0:p}" -f (($Item.Index + 1)/$Count)

                $This.Update(0, "[~] ($Status) [$($Item.Name)]")

                If ($This.Test)
                {
                    $This.InstallWindowsFeature($Item.Name, $True)

                    $This.Update(1, "[+] ($Status) [WhatIf: $($Item.Name)]")
                }
                Else
                {
                    $Result = $This.InstallWindowsFeature($Item.Name, $False)

                    if ($Null -eq $Result -or !$Result.Success)
                    {
                        If ($Item.Name -eq "AD-Domain-Services")
                        {
                            $This.Error("Exception [!] Required feature AD-Domain-Services installation failed")
                        }

                        $This.Update(0, "Feature [!] '$($Item.Name)' not installed")
                        Continue
                    }

                    $This.Execution.Result += $Result

                    $Item.State   = $True
                    $Item.Enable  = $False
                    $Item.Install = $False
                    $Item.Restart = $Result.RestartNeeded -eq "Yes"

                    $This.Update(1, "[+] ($Status) [$($Item.Name)]")
                }
            }

            $AnyRestarts = @($This.Execution.Result | ? RestartNeeded -eq Yes)

            If (!$This.Test -and $AnyRestarts.Count -gt 0)
            {
                $This.Update(0, "[!] Reboot required to proceed, writing progress to disk")

                $This.Save()
                $This.RegisterScheduledTask()

                $This.Write(0, "Restarting [~] $($This.MachineName())")

                Start-Process -FilePath "shutdown.exe" -ArgumentList "/r /t 5" -WindowStyle Hidden

                Return $False
            }

            Return $True
        }
        Promote()
        {
            $This.Update(0, "Promoting [~] Domain Controller -> $($This.MachineName())")
            
            Try
            {
                Import-Module ADDSDeployment -ErrorAction Stop
            }
            Catch
            {
                $This.Error("[!] Unable to load ADDSDeployment: $($_.Exception.Message)")
                Return
            }

            $Splat = $This.Profile.Parameters()

            $Splat["SafeModeAdministratorPassword"] = $This.Dsrm.Object.SecurePassword

            If ($This.Profile.Command.Slot -ne 0 -and $This.Credential.Object)
            {
                $Splat["Credential"] = $This.Credential.ToPsCredential()
            }

            $This.Execution.Output = $Splat

            if ($This.Test)
            {
                $This.Write(0, "Testing [~] Domain Controller Installation")
                
                Switch ($This.Profile.Command.Slot)
                {
                    {$_ -eq 0}   { Test-ADDSForestInstallation           @Splat }
                    {$_ -in 1,2} { Test-ADDSDomainInstallation           @Splat }
                    {$_ -eq 3}   { Test-ADDSDomainControllerInstallation @Splat }
                }

                Return
            }
            
            $This.Write(0, "Executing [~] Domain Controller Installation")

            $This.Phase = [FEDCPromoPhase]::Verify
            $This.Save()
            $This.RegisterScheduledTask()

            Try
            {
                Switch ($This.Profile.Command.Slot)
                {
                    {$_ -eq   0} { Install-ADDSForest           @Splat -Confirm:$False -EA Stop }
                    {$_ -in 1,2} { Install-ADDSDomain           @Splat -Confirm:$False -EA Stop }
                    {$_ -eq   3} { Install-ADDSDomainController @Splat -Confirm:$False -EA Stop }
                }
            }
            Catch
            {
                $This.Phase = [FEDCPromoPhase]::Promote
                $This.Save()

                $This.Write(1, "Exception [!] Promotion failed: $($_.Exception.Message)")
                Throw
            }
        }
        [Bool] Verify()
        {
            $This.Write(0, "Verifying [~] Domain Controller Installation")

            Try
            {
                $Computer = Get-CimInstance Win32_ComputerSystem -EA Stop

                If ($Computer.DomainRole -notin 4,5)
                {
                    Throw "System is not a domain controller"
                }

                $Service = Get-Service NTDS -EA Stop

                If ($Service.Status -ne "Running")
                {
                    Throw "Active Directory Domain Services is not running"
                }

                ForEach ($Name in "SYSVOL", "NETLOGON")
                {
                    $Share = Get-SmbShare -Name $Name -EA Stop

                    If (!$Share)
                    {
                        Throw "$Name share is unavailable"
                    }
                }

                Import-Module ActiveDirectory -EA Stop

                $DC = Get-ADDomainController -Identity $This.MachineName() -EA Stop

                If (!$DC)
                {
                    Throw "Local domain controller could not be found in Active Directory"
                }

                $This.Update(1, "Verified [+] Domain Controller -> $($DC.HostName)")

                Return $True
            }
            Catch
            {
                $This.Write(1, "Failed [!] Domain Controller Verification: $($_.Exception.Message)")

                Return $False
            }
        }
        Execute()
        {
            $Ctrl = $This

            If ($Ctrl.Xaml -and $Ctrl.Xaml.IO.IsVisible)
            {
                $Ctrl.Xaml.IO.Close()
            }

            Switch -Regex ($Ctrl.Phase.ToString())
            {
                Initial
                {
                    $Ctrl.Phase = [FEDCPromoPhase]::Feature

                    If (!$Ctrl.Test)
                    {
                        $Ctrl.Save()
                    }

                    $Ctrl.Execute()
                }
                Feature
                {
                    Switch ($This.Feature.Output | ? Name -eq Dns | ? State)
                    {
                        $True
                        {
                            $This.Error("[!] Dns currently installed, it is highly recommended to remove it first")
                        }
                    }
                    
                    $This.Execution.Assign($This.Feature.Exfiltrate())

                    If ($This.Execution.Feature.Count -eq 0 -or $This.Features())
                    {
                        If (!$This.Test)
                        {
                            $This.Phase = [FEDCPromoPhase]::Promote
                        }

                        $This.Promote()
                    }
                }
                Promote
                {
                    $Ctrl.Promote()
                }
                Verify
                {
                    If ($Ctrl.Verify())
                    {
                        $Ctrl.UnregisterScheduledTask()
                    }
                }
            }
        }
    }

    Switch ([UInt32]!!$InputPath)
    {
        0 
        { 
            $Ctrl      = [FEDCPromoController]::New($Mode)

            If (!$Ctrl.Xaml.IO.DialogResult)
            {
                $Ctrl.Write(1, "Exception [!] Either the user canceled, or the dialog failed")
            }
        }
        1
        {
            $Ctrl = [FEDCPromoController]::New($Mode, $InputPath)
        }
    }
}
