---Standard Date
SELECT SaleDate, CONVERT(DATE, SaleDate) AS NewDate
FROM DataProcessingProject.dbo.NashvilleData;


---Update the column in the dataset
UPDATE DataProcessingProject.dbo.NashvilleData
SET SaleDate = CONVERT(DATE, SaleDate);


---Check
SELECT *
FROM DataProcessingProject.dbo.NashvilleData;


---Populate Property Address Data

SELECT nash1.ParcelID, nash1.PropertyAddress, nash2.ParcelID, nash2.PropertyAddress, 
ISNULL(nash1.PropertyAddress,nash2.PropertyAddress)
FROM DataProcessingProject.dbo.NashvilleData nash1
JOIN DataProcessingProject.dbo.NashvilleData nash2
on nash1.ParcelID = nash2.ParcelID
AND nash1.[UniqueID] <> nash2.[UniqueID]
WHERE nash1.PropertyAddress is NULL;


Update nash1
SET PropertyAddress = ISNULL(nash1.PropertyAddress,nash2.PropertyAddress)
FROM DataProcessingProject.dbo.NashvilleData nash1
JOIN DataProcessingProject.dbo.NashvilleData nash2
on nash1.ParcelID = nash2.ParcelID
AND nash1.[UniqueID] <> nash2.[UniqueID]
WHERE nash1.PropertyAddress is NULL;

---Check
SELECT * 
FROM DataProcessingProject.dbo.NashvilleData
WHERE PropertyAddress is NULL;

-------------------------------------------------------------------------------------------------------------

---Separate Address, State and City Using SUBSTRING
SELECT PropertyAddress
FROM DataProcessingProject.dbo.NashvilleData


SELECT
SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) -1 ) as Address,
SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) +1 , LEN(PropertyAddress)) as City
FROM DataProcessingProject.dbo.NashvilleData;

---Add Column

IF COL_LENGTH('DataProcessingProject.dbo.NashvilleData', 'PropertyStreetAddress') IS NOT NULL
BEGIN
    ALTER TABLE DataProcessingProject.dbo.NashvilleData
    DROP COLUMN PropertyStreetAddress;
END


ALTER TABLE  DataProcessingProject.dbo.NashvilleData
ADD PropertyStreetAddress nvarchar (260);


UPDATE DataProcessingProject.dbo.NashvilleData 
SET PropertyStreetAddress = SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) -1 );


---Add Column

IF COL_LENGTH('DataProcessingProject.dbo.NashvilleData', 'PropertyCity') IS NOT NULL
BEGIN
    ALTER TABLE DataProcessingProject.dbo.NashvilleData
    DROP COLUMN PropertyCity;
END


ALTER TABLE  DataProcessingProject.dbo.NashvilleData
ADD PropertyCity nvarchar (260);



---Update the column in the dataset
UPDATE DataProcessingProject.dbo.NashvilleData 
SET PropertyCity = SUBSTRING(PropertyAddress, CHARINDEX(',', PropertyAddress) +1 , LEN(PropertyAddress));

---Check
SELECT *
FROM DataProcessingProject.dbo.NashvilleData;

---Separate OwnerAddressColumn using PARSENAME

SELECT
PARSENAME(REPLACE(OwnerAddress,',','.'), 3)
,PARSENAME(REPLACE(OwnerAddress,',','.'), 2)
,PARSENAME(REPLACE(OwnerAddress,',','.'), 1)
FROM DataProcessingProject.dbo.NashvilleData;


---Add Column

IF COL_LENGTH('DataProcessingProject.dbo.NashvilleData', 'OnwerAddressNew') IS NOT NULL
BEGIN
    ALTER TABLE DataProcessingProject.dbo.NashvilleData
    DROP COLUMN OnwerAddressNew;
END


ALTER TABLE  DataProcessingProject.dbo.NashvilleData
ADD OnwerAddressNew nvarchar (260);



UPDATE DataProcessingProject.dbo.NashvilleData 
SET OnwerAddressNew = PARSENAME(REPLACE(OwnerAddress,',','.'), 3);


---Another Column City
IF COL_LENGTH('DataProcessingProject.dbo.NashvilleData', 'OnwerCity') IS NOT NULL
BEGIN
    ALTER TABLE DataProcessingProject.dbo.NashvilleData
    DROP COLUMN OnwerCity;
END

ALTER TABLE  DataProcessingProject.dbo.NashvilleData
ADD OnwerCity nvarchar (260);


UPDATE DataProcessingProject.dbo.NashvilleData 
SET OnwerCity = PARSENAME(REPLACE(OwnerAddress,',','.'), 2);



---Add Column State

IF COL_LENGTH('DataProcessingProject.dbo.NashvilleData', 'OwnerStateAddress') IS NOT NULL
BEGIN
    ALTER TABLE DataProcessingProject.dbo.NashvilleData
    DROP COLUMN OwnerStateAddress;
END


ALTER TABLE DataProcessingProject.dbo.NashvilleData
ADD OwnerStateAddress NVARCHAR(260);


UPDATE DataProcessingProject.dbo.NashvilleData
SET OwnerStateAddress = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1);

SELECT *
FROM DataProcessingProject.dbo.NashvilleData;

---------------------------------------------------------------------------------------------------------------------------



---CHANGE Y & N to Yes & No

SELECT distinct(SoldAsVacant)
FROM DataProcessingProject.dbo.NashvilleData;


SELECT SoldAsVacant
,CASE when SoldAsVacant = 'Y' THEN 'Yes'
      when SoldAsVacant = 'N' THEN 'No'
      ELSE SoldAsVacant
      END
FROM DataProcessingProject.dbo.NashvilleData;

Update DataProcessingProject.dbo.NashvilleData
SET SoldAsVacant = CASE when SoldAsVacant = 'Y' THEN 'Yes'
      when SoldAsVacant = 'N' THEN 'No'
      ELSE SoldAsVacant
      END


SELECT *
FROM DataProcessingProject.dbo.NashvilleData;

----------------------------------------------------------------------------------------------------------------

---Remove Duplicates
WITH RowNumbCTE AS (
SELECT *,
     ROW_NUMBER() OVER (
     PARTITION BY ParcelID,
                  PropertyAddress,
                  SalePrice,
                  SaleDate,
                  LegalReference
                  ORDER BY
                    UniqueID
                     ) row_num
FROM DataProcessingProject.dbo.NashvilleData
)
SELECT *
---DELETE
FROM RowNumbCTE
where row_num > 1
order by PropertyAddress

---------------------------------------------------------------------------------------------------------------------------------
---DELETE UNUSED COLUMNS

ALTER TABLE DataProcessingProject.dbo.NashvilleData
DROP COLUMN PropertyAddress, OwnerAddress, TaxDistrict;

SELECT * 
FROM DataProcessingProject.dbo.NashvilleData;














